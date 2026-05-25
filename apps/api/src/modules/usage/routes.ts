import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { and, eq, gte, isNull } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError, newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents, budgets, runs } from "../../db/schema.js";
import { budgetSchema } from "../auth/schema.js";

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
      return aggregateUsage(deps, request.userId);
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
      return aggregateUsage(deps, request.userId, id);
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

async function aggregateUsage(
  deps: AppDeps,
  userId: string,
  agentId?: string,
) {
  const since = new Date();
  since.setDate(since.getDate() - 30);
  const conditions = [
    eq(runs.userId, userId),
    gte(runs.createdAt, since),
  ];
  if (agentId) {
    conditions.push(eq(runs.agentId, agentId));
  }
  const rows = await deps.db.query.runs.findMany({
    where: and(...conditions),
  });
  let totalIn = 0;
  let totalOut = 0;
  for (const row of rows) {
    const usage = row.usage as Record<string, number> | null;
    if (usage) {
      totalIn += usage["inputTokens"] ?? usage["tokensIn"] ?? 0;
      totalOut += usage["outputTokens"] ?? usage["tokensOut"] ?? 0;
    }
  }
  return {
    totalTokensIn: totalIn,
    totalTokensOut: totalOut,
    runCount: rows.length,
    periodStart: since.toISOString(),
    periodEnd: new Date().toISOString(),
  };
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
