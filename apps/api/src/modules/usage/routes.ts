import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { and, desc, eq, gte, isNull } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError, newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents, budgets, runs } from "../../db/schema.js";
import { budgetSchema } from "../auth/schema.js";

const USAGE_PERIOD_DAYS = 30;
const RECENT_RUNS_LIMIT = 10;

/** Usage aggregates and soft budget configuration. */
export async function registerUsageRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.get(
    "/v1/me/usage",
    { preHandler: requireAuth },
    async (request, _reply) => {
      if (!request.userId) {
        return;
      }
      return buildUsageDashboard(deps, request.userId);
    },
  );

  r.get(
    "/v1/agents/:id/usage",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const agent = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!agent) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      return buildUsageDashboard(deps, request.userId, id);
    },
  );

  r.get(
    "/v1/me/budget",
    { preHandler: requireAuth },
    async (request, _reply) => {
      if (!request.userId) {
        return { budget: null };
      }
      const period =
        (request.query as { period?: string }).period?.trim() || "daily";
      const row = await deps.db.query.budgets.findFirst({
        where: and(
          eq(budgets.userId, request.userId),
          isNull(budgets.agentId),
          eq(budgets.period, period),
        ),
      });
      return { budget: row ? formatBudget(row) : null };
    },
  );

  r.put(
    "/v1/me/budget",
    { preHandler: requireAuth, schema: { body: budgetSchema } },
    async (request, _reply) => {
      if (!request.userId) {
        return;
      }
      const body = request.body;
      const row = await upsertBudget(deps.db, {
        userId: request.userId,
        agentId: null,
        period: body.period,
        tokenCeiling: body.tokenCeiling,
        warnAtPct: body.warnAtPct ?? 80,
      });
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "budget_changed",
        payload: { period: body.period },
      });
      return formatBudget(row);
    },
  );

  r.put(
    "/v1/agents/:id/budget",
    {
      preHandler: requireAuth,
      schema: { body: budgetSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const agent = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!agent) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      const body = request.body;
      const row = await upsertBudget(deps.db, {
        userId: request.userId,
        agentId: id,
        period: body.period === "daily" ? "daily" : "agent",
        tokenCeiling: body.tokenCeiling,
        warnAtPct: body.warnAtPct ?? 80,
      });
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "budget_changed",
        payload: { agentId: id },
      });
      return formatBudget(row);
    },
  );
}

async function buildUsageDashboard(
  deps: AppDeps,
  userId: string,
  agentId?: string,
) {
  const periodEnd = new Date();
  const periodStart = new Date();
  periodStart.setDate(periodStart.getDate() - USAGE_PERIOD_DAYS);

  const conditions = [
    eq(runs.userId, userId),
    gte(runs.createdAt, periodStart),
  ];
  if (agentId) {
    conditions.push(eq(runs.agentId, agentId));
  }

  const rows = await deps.db.query.runs.findMany({
    where: and(...conditions),
    orderBy: [desc(runs.createdAt)],
  });

  let totalIn = 0;
  let totalOut = 0;
  let totalCostUsd = 0;
  let hasCost = false;

  for (const row of rows) {
    const usage = row.usage as Record<string, number> | null;
    if (usage) {
      totalIn += usage["inputTokens"] ?? usage["tokensIn"] ?? 0;
      totalOut += usage["outputTokens"] ?? usage["tokensOut"] ?? 0;
    }
    if (row.costUsd != null) {
      hasCost = true;
      totalCostUsd += Number(row.costUsd);
    }
  }

  const budgetRow = await deps.db.query.budgets.findFirst({
    where: and(
      eq(budgets.userId, userId),
      agentId ? eq(budgets.agentId, agentId) : isNull(budgets.agentId),
      eq(budgets.period, "daily"),
    ),
  });

  const budgetTokensUsed = budgetRow
    ? sumTokensForBudgetWindow(rows, budgetRow.period)
    : 0;

  const recentRuns = rows.slice(0, RECENT_RUNS_LIMIT).map((row) => {
    const usage = row.usage as Record<string, number> | null;
    const tokensIn = usage?.["inputTokens"] ?? usage?.["tokensIn"] ?? 0;
    const tokensOut = usage?.["outputTokens"] ?? usage?.["tokensOut"] ?? 0;
    return {
      id: row.id,
      createdAt: row.createdAt.toISOString(),
      status: row.status,
      tokensIn,
      tokensOut,
      totalTokens: tokensIn + tokensOut,
      costUsd: row.costUsd != null ? Number(row.costUsd) : null,
      promptPreview: truncatePrompt(row.prompt),
    };
  });

  return {
    periodDays: USAGE_PERIOD_DAYS,
    periodStart: periodStart.toISOString(),
    periodEnd: periodEnd.toISOString(),
    totalTokensIn: totalIn,
    totalTokensOut: totalOut,
    totalTokens: totalIn + totalOut,
    totalCostUsd: hasCost ? roundUsd(totalCostUsd) : null,
    runCount: rows.length,
    budget: budgetRow
      ? {
          ...formatBudget(budgetRow),
          tokensUsed: budgetTokensUsed,
          percentUsed: Math.min(
            100,
            Math.round((budgetTokensUsed / budgetRow.tokenCeiling) * 100),
          ),
        }
      : null,
    recentRuns,
  };
}

function sumTokensForBudgetWindow(
  rows: Array<{
    usage: unknown;
    finishedAt: Date | null;
    createdAt: Date;
  }>,
  period: string,
): number {
  const cutoff = new Date();
  if (period === "daily") {
    cutoff.setDate(cutoff.getDate() - 1);
  } else {
    cutoff.setDate(cutoff.getDate() - USAGE_PERIOD_DAYS);
  }

  let total = 0;
  for (const row of rows) {
    const anchor = row.finishedAt ?? row.createdAt;
    if (anchor < cutoff) {
      continue;
    }
    const usage = row.usage as Record<string, number> | null;
    if (!usage) {
      continue;
    }
    total +=
      (usage["inputTokens"] ?? usage["tokensIn"] ?? 0) +
      (usage["outputTokens"] ?? usage["tokensOut"] ?? 0);
  }
  return total;
}

function truncatePrompt(prompt: string): string {
  const trimmed = prompt.trim().replace(/\s+/g, " ");
  if (trimmed.length <= 72) {
    return trimmed;
  }
  return `${trimmed.slice(0, 69)}…`;
}

function roundUsd(value: number): number {
  return Math.round(value * 100) / 100;
}

function formatBudget(row: typeof budgets.$inferSelect) {
  return {
    id: row.id,
    agentId: row.agentId,
    tokenCeiling: row.tokenCeiling,
    period: row.period,
    warnAtPct: row.warnAtPct,
  };
}

async function upsertBudget(
  deps: AppDeps["db"],
  input: {
    userId: string;
    agentId: string | null;
    period: string;
    tokenCeiling: number;
    warnAtPct: number;
  },
): Promise<typeof budgets.$inferSelect> {
  const existing = await deps.query.budgets.findFirst({
    where: and(
      eq(budgets.userId, input.userId),
      input.agentId
        ? eq(budgets.agentId, input.agentId)
        : isNull(budgets.agentId),
      eq(budgets.period, input.period),
    ),
  });
  if (existing) {
    const [row] = await deps
      .update(budgets)
      .set({
        tokenCeiling: input.tokenCeiling,
        warnAtPct: input.warnAtPct,
      })
      .where(eq(budgets.id, existing.id))
      .returning();
    return row!;
  }
  const [row] = await deps
    .insert(budgets)
    .values({
      id: newId(),
      userId: input.userId,
      agentId: input.agentId,
      period: input.period,
      tokenCeiling: input.tokenCeiling,
      warnAtPct: input.warnAtPct,
    })
    .returning();
  return row!;
}
