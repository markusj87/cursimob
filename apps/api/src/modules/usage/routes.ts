import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { and, desc, eq, gte, isNull, sql } from "drizzle-orm";
import type { RunEvent } from "@cursimob/contracts";
import { normalizeUsageRecord, usageTokensFromRunEvent } from "@cursimob/shared";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError, newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents, budgets, runs } from "../../db/schema.js";
import { budgetSchema } from "../auth/schema.js";

const USAGE_PERIOD_DAYS = 30;
const DEFAULT_RECENT_RUNS_PAGE_SIZE = 10;
const MAX_RECENT_RUNS_PAGE_SIZE = 50;

interface UsageQuery {
  runsPage?: string;
  runsPageSize?: string;
  recentRunsOnly?: string;
}

/** Usage aggregates and soft budget configuration. */
export async function registerUsageRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.get(
    "/v1/me/usage",
    {
      preHandler: requireAuth,
      config: { rateLimit: { max: 60, timeWindow: "1 minute" } },
    },
    async (request, _reply) => {
      if (!request.userId) {
        return;
      }
      const query = request.query as UsageQuery;
      const runsPage = parseNonNegativeInt(query.runsPage, 0);
      const runsPageSize = Math.min(
        MAX_RECENT_RUNS_PAGE_SIZE,
        Math.max(
          1,
          parsePositiveInt(query.runsPageSize, DEFAULT_RECENT_RUNS_PAGE_SIZE),
        ),
      );
      const recentRunsOnly = parseBoolean(query.recentRunsOnly);
      return buildUsageDashboard(deps, request.userId, {
        runsPage,
        runsPageSize,
        recentRunsOnly,
      });
    },
  );

  r.get(
    "/v1/agents/:id/usage",
    {
      preHandler: requireAuth,
      config: { rateLimit: { max: 30, timeWindow: "1 minute" } },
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
      return buildUsageDashboard(deps, request.userId, {
        agentId: id,
        runsPage: 0,
        runsPageSize: DEFAULT_RECENT_RUNS_PAGE_SIZE,
      });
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
  options: {
    agentId?: string;
    runsPage?: number;
    runsPageSize?: number;
    recentRunsOnly?: boolean;
  } = {},
) {
  const runsPage = options.runsPage ?? 0;
  const runsPageSize = options.runsPageSize ?? DEFAULT_RECENT_RUNS_PAGE_SIZE;
  const agentId = options.agentId;
  const periodEnd = new Date();
  const periodStart = new Date();
  periodStart.setDate(periodStart.getDate() - USAGE_PERIOD_DAYS);

  const periodConditions = [
    eq(runs.userId, userId),
    gte(runs.createdAt, periodStart),
  ];
  if (agentId) {
    periodConditions.push(eq(runs.agentId, agentId));
  }
  const periodWhere = and(...periodConditions);

  const offset = runsPage * runsPageSize;
  const pageRows = await deps.db.query.runs.findMany({
    where: periodWhere,
    orderBy: [desc(runs.createdAt)],
    limit: runsPageSize,
    offset,
    columns: {
      id: true,
      createdAt: true,
      status: true,
      usage: true,
      costUsd: true,
      prompt: true,
    },
  });

  const usageByRunId = await resolveRunUsageMap(deps.db, pageRows);
  const recentRuns = pageRows.map((row) => {
    const usage = usageByRunId.get(row.id);
    const tokensIn = usage?.inputTokens ?? 0;
    const tokensOut = usage?.outputTokens ?? 0;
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

  const countResult = await deps.db.execute(sql<{ run_count: number }>`
    SELECT COUNT(*)::int AS run_count
    FROM runs
    WHERE ${periodWhere}
  `);
  const runCount = Number(countResult.rows[0]?.["run_count"] ?? 0);
  const recentRunsHasMore = offset + pageRows.length < runCount;

  if (options.recentRunsOnly) {
    return {
      periodDays: USAGE_PERIOD_DAYS,
      periodStart: periodStart.toISOString(),
      periodEnd: periodEnd.toISOString(),
      totalTokensIn: 0,
      totalTokensOut: 0,
      totalTokens: 0,
      totalCostUsd: null,
      runCount,
      recentRunsPage: runsPage,
      recentRunsPageSize: runsPageSize,
      recentRunsTotal: runCount,
      recentRunsHasMore,
      budget: null,
      recentRuns,
    };
  }

  const aggregates = await deps.db.execute<{
    total_in: number;
    total_out: number;
    cost_count: number;
    total_cost: string | number | null;
  }>(sql`
    SELECT
      COALESCE(SUM(
        COALESCE(
          NULLIF((usage->>'inputTokens')::int, 0),
          NULLIF((usage->>'tokensIn')::int, 0),
          0
        )
      ), 0)::int AS total_in,
      COALESCE(SUM(
        COALESCE(
          NULLIF((usage->>'outputTokens')::int, 0),
          NULLIF((usage->>'tokensOut')::int, 0),
          0
        )
      ), 0)::int AS total_out,
      COUNT(cost_usd)::int AS cost_count,
      COALESCE(SUM(cost_usd), 0) AS total_cost
    FROM runs
    WHERE ${periodWhere}
  `);
  const aggregateRow = aggregates.rows[0];
  const totalIn = Number(aggregateRow?.total_in ?? 0);
  const totalOut = Number(aggregateRow?.total_out ?? 0);
  const hasCost = Number(aggregateRow?.cost_count ?? 0) > 0;
  const totalCostUsd = hasCost ? Number(aggregateRow?.total_cost ?? 0) : null;

  const budgetRow = await deps.db.query.budgets.findFirst({
    where: and(
      eq(budgets.userId, userId),
      agentId ? eq(budgets.agentId, agentId) : isNull(budgets.agentId),
      eq(budgets.period, "daily"),
    ),
  });

  const budgetTokensUsed = budgetRow
    ? await sumBudgetWindowTokens(deps, userId, agentId, budgetRow.period)
    : 0;

  return {
    periodDays: USAGE_PERIOD_DAYS,
    periodStart: periodStart.toISOString(),
    periodEnd: periodEnd.toISOString(),
    totalTokensIn: totalIn,
    totalTokensOut: totalOut,
    totalTokens: totalIn + totalOut,
    totalCostUsd: hasCost ? roundUsd(totalCostUsd!) : null,
    runCount,
    recentRunsPage: runsPage,
    recentRunsPageSize: runsPageSize,
    recentRunsTotal: runCount,
    recentRunsHasMore,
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

async function sumBudgetWindowTokens(
  deps: AppDeps,
  userId: string,
  agentId: string | undefined,
  period: string,
): Promise<number> {
  const cutoff = new Date();
  if (period === "daily") {
    cutoff.setDate(cutoff.getDate() - 1);
  } else {
    cutoff.setDate(cutoff.getDate() - USAGE_PERIOD_DAYS);
  }

  const conditions = [
    eq(runs.userId, userId),
    gte(sql`COALESCE(${runs.finishedAt}, ${runs.createdAt})`, cutoff),
  ];
  if (agentId) {
    conditions.push(eq(runs.agentId, agentId));
  }

  const result = await deps.db.execute<{ total_tokens: number }>(sql`
    SELECT COALESCE(SUM(
      COALESCE(
        NULLIF((usage->>'inputTokens')::int, 0),
        NULLIF((usage->>'tokensIn')::int, 0),
        0
      ) +
      COALESCE(
        NULLIF((usage->>'outputTokens')::int, 0),
        NULLIF((usage->>'tokensOut')::int, 0),
        0
      )
    ), 0)::int AS total_tokens
    FROM runs
    WHERE ${and(...conditions)}
  `);

  return Number(result.rows[0]?.total_tokens ?? 0);
}

async function resolveRunUsageMap(
  db: AppDeps["db"],
  rows: Array<{ id: string; usage: unknown }>,
): Promise<Map<string, { inputTokens: number; outputTokens: number }>> {
  const map = new Map<string, { inputTokens: number; outputTokens: number }>();
  const missingIds: string[] = [];

  for (const row of rows) {
    const normalized = normalizeUsageRecord(row.usage);
    if (normalized) {
      map.set(row.id, normalized);
      continue;
    }
    missingIds.push(row.id);
  }

  if (missingIds.length === 0) {
    return map;
  }

  const events = await db.execute<{
    run_id: string;
    payload: RunEvent;
  }>(sql`
    SELECT DISTINCT ON (run_id)
      run_id,
      payload
    FROM run_events
    WHERE run_id IN (${sql.join(
      missingIds.map((id) => sql`${id}`),
      sql`, `,
    )})
      AND type = 'usage'
    ORDER BY run_id, seq DESC
  `);

  for (const event of events.rows) {
    const normalized = usageTokensFromRunEvent(event.payload);
    if (normalized) {
      map.set(event.run_id, normalized);
    }
  }

  return map;
}

function parseNonNegativeInt(value: string | undefined, fallback: number): number {
  const parsed = Number.parseInt(value ?? "", 10);
  return Number.isFinite(parsed) && parsed >= 0 ? parsed : fallback;
}

function parsePositiveInt(value: string | undefined, fallback: number): number {
  const parsed = Number.parseInt(value ?? "", 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

function parseBoolean(value: string | undefined): boolean {
  if (!value) {
    return false;
  }
  const normalized = value.trim().toLowerCase();
  return normalized === "1" || normalized === "true" || normalized === "yes";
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
