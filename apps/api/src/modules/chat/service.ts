import { and, eq, inArray, sql } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents, messages, runs } from "../../db/schema.js";
import type { StartRunJob } from "../../lib/queue.js";

const ACTIVE_STATUSES = ["queued", "creating", "running", "cancelling"];

/** Creates runs and enqueues worker jobs. */
export class ChatService {
  constructor(private readonly deps: AppDeps) {}

  async startRun(input: {
    userId: string;
    agentId: string;
    idempotencyKey: string;
    prompt: string;
    model?: string;
    params?: Array<{ id: string; value: string }>;
    mode?: string;
  }): Promise<
    | { ok: true; runId: string }
    | { ok: false; code: string; message: string; details?: Record<string, unknown> }
  > {
    const agent = await this.deps.db.query.agents.findFirst({
      where: and(
        eq(agents.id, input.agentId),
        eq(agents.userId, input.userId),
      ),
    });
    if (!agent) {
      return { ok: false, code: "not_found", message: "Agent not found" };
    }

    const existing = await this.deps.db.query.runs.findFirst({
      where: and(
        eq(runs.agentId, input.agentId),
        eq(runs.idempotencyKey, input.idempotencyKey),
      ),
    });
    if (existing) {
      return { ok: true, runId: existing.id };
    }

    const active = await this.deps.db.query.runs.findFirst({
      where: and(
        eq(runs.agentId, input.agentId),
        inArray(runs.status, ACTIVE_STATUSES),
      ),
    });
    if (active) {
      return {
        ok: false,
        code: "agent_busy",
        message: "Agent already has an active run",
      };
    }

    const budgetBlock = await this.checkBudget(input.userId, input.agentId);
    if (budgetBlock) {
      return budgetBlock;
    }

    const runId = newId();
    await this.deps.db.insert(runs).values({
      id: runId,
      agentId: input.agentId,
      userId: input.userId,
      status: "queued",
      prompt: input.prompt,
      idempotencyKey: input.idempotencyKey,
      model: input.model ?? agent.defaultModel,
      params: input.params ?? agent.defaultParams ?? undefined,
      mode: input.mode ?? agent.defaultMode,
      startedAt: new Date(),
    });
    await this.deps.db.insert(messages).values({
      id: newId(),
      runId,
      role: "user",
      content: input.prompt,
    });

    const job: StartRunJob = {
      runId,
      agentId: input.agentId,
      userId: input.userId,
      cursorAgentId: agent.cursorAgentId,
      prompt: input.prompt,
      model: input.model ?? agent.defaultModel,
      params: input.params ?? agent.defaultParams ?? undefined,
      mode: input.mode ?? agent.defaultMode,
    };
    await this.deps.runQueue.add("start-run", job, { jobId: runId });

    await writeAudit(this.deps.db, {
      userId: input.userId,
      action: "run_started",
      payload: { runId, agentId: input.agentId },
    });

    return { ok: true, runId };
  }

  private async checkBudget(
    userId: string,
    agentId: string,
  ): Promise<
    | { ok: false; code: string; message: string }
    | null
  > {
    const rows = await this.deps.db.execute(sql`
      SELECT token_ceiling FROM budgets
      WHERE user_id = ${userId}
        AND (agent_id = ${agentId} OR (agent_id IS NULL AND period = 'daily'))
      LIMIT 1
    `);
    const ceiling = (rows.rows[0] as { token_ceiling?: number } | undefined)
      ?.token_ceiling;
    if (!ceiling) {
      return null;
    }
    const usageRows = await this.deps.db.execute(sql`
      SELECT COALESCE(SUM((usage->>'inputTokens')::int), 0)
           + COALESCE(SUM((usage->>'outputTokens')::int), 0) AS total
      FROM runs
      WHERE user_id = ${userId}
        AND agent_id = ${agentId}
        AND finished_at > NOW() - INTERVAL '1 day'
    `);
    const total = Number(
      (usageRows.rows[0] as { total?: string } | undefined)?.total ?? 0,
    );
    if (total >= ceiling) {
      return {
        ok: false,
        code: "validation_error",
        message: "Soft token budget exceeded for this agent",
      };
    }
    return null;
  }
}
