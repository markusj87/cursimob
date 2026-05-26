import { and, eq, inArray, sql } from "drizzle-orm";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { RunEvent } from "@cursimob/contracts";
import type { AppDeps } from "../../app.js";
import { isUnsupportedCloudRunMode } from "@cursimob/cursor";
import { newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents, messages, runEvents, runs } from "../../db/schema.js";
import type { StartRunJob } from "../../lib/queue.js";
import { allocateRunEventSeq } from "../../lib/run-event-seq.js";
import { MAX_IDEMPOTENCY_KEY_LENGTH } from "../auth/schema.js";

const ACTIVE_STATUSES = ["queued", "running", "cancelling"];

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
    requestId?: string;
    runInput?: {
      images?: Array<{ data: string; mimeType: string }>;
      skills?: Record<string, { description: string; prompt: string }>;
    };
  }): Promise<
    | { ok: true; runId: string }
    | { ok: false; code: string; message: string; details?: Record<string, unknown> }
  > {
    if (input.idempotencyKey.length > MAX_IDEMPOTENCY_KEY_LENGTH) {
      return {
        ok: false,
        code: "validation_error",
        message: "Idempotency-Key is too long",
      };
    }

    const agent = await this.deps.db.query.agents.findFirst({
      where: and(
        eq(agents.id, input.agentId),
        eq(agents.userId, input.userId),
      ),
    });
    if (!agent) {
      return { ok: false, code: "not_found", message: "Agent not found" };
    }

    const requestedMode = input.mode ?? agent.defaultMode;
    if (isUnsupportedCloudRunMode(requestedMode)) {
      return {
        ok: false,
        code: "validation_error",
        message:
          "Ask and Debug modes are not supported for cloud agents yet. Use Agent to implement changes or Plan to explore first.",
      };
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

    const budgetBlock = await this.checkBudget(input.userId, input.agentId);
    if (budgetBlock) {
      return budgetBlock;
    }

    const runId = newId();
    const images = input.runInput?.images;
    const skills =
      input.runInput?.skills && Object.keys(input.runInput.skills).length > 0
        ? input.runInput.skills
        : undefined;
    const persistedRunInput =
      images?.length || skills
        ? {
            ...(images?.length ? { images } : {}),
            ...(skills ? { skills } : {}),
          }
        : undefined;
    const job: StartRunJob = {
      runId,
      ...(input.requestId ? { requestId: input.requestId } : {}),
    };

    try {
      await this.deps.db.transaction(async (tx) => {
        const active = await tx.query.runs.findFirst({
          where: and(
            eq(runs.agentId, input.agentId),
            inArray(runs.status, ACTIVE_STATUSES),
          ),
        });
        if (active) {
          throw new AgentBusyError();
        }

        await tx.insert(runs).values({
          id: runId,
          agentId: input.agentId,
          userId: input.userId,
          status: "queued",
          prompt: input.prompt,
          idempotencyKey: input.idempotencyKey,
          model: input.model ?? agent.defaultModel,
          params: input.params ?? agent.defaultParams ?? undefined,
          mode: input.mode ?? agent.defaultMode,
          runInput: persistedRunInput,
        });
        await tx.insert(messages).values({
          id: newId(),
          runId,
          role: "user",
          content: input.prompt,
        });
      });
    } catch (error) {
      if (error instanceof AgentBusyError) {
        return {
          ok: false,
          code: "agent_busy",
          message: "Agent already has an active run",
        };
      }
      if (isUniqueViolation(error)) {
        const dup = await this.deps.db.query.runs.findFirst({
          where: and(
            eq(runs.agentId, input.agentId),
            eq(runs.idempotencyKey, input.idempotencyKey),
          ),
        });
        if (dup) {
          return { ok: true, runId: dup.id };
        }
        return {
          ok: false,
          code: "agent_busy",
          message: "Agent already has an active run",
        };
      }
      throw error;
    }

    try {
      await this.deps.runQueue.add("start-run", job, { jobId: runId });
    } catch (error) {
      await this.deps.db
        .update(runs)
        .set({
          status: "error",
          finishedAt: new Date(),
          errorCode: "internal_error",
        })
        .where(eq(runs.id, runId));
      const seq = await allocateRunEventSeq(this.deps.db, runId);
      const event: RunEvent = {
        type: "error",
        code: "internal_error",
        message: "Failed to enqueue run",
        retryable: true,
      };
      await this.deps.db.insert(runEvents).values({
        runId,
        seq,
        type: "error",
        payload: event,
      });
      await this.deps.publisher.publish(
        runId,
        runEventEnvelopeSchema.parse({ seq, event }),
      );
      throw error;
    }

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
  ): Promise<{ ok: false; code: string; message: string } | null> {
    const rows = await this.deps.db.execute(sql`
      SELECT token_ceiling FROM budgets
      WHERE user_id = ${userId}
        AND (agent_id = ${agentId} OR (agent_id IS NULL AND period = 'daily'))
      ORDER BY CASE WHEN agent_id = ${agentId} THEN 0 ELSE 1 END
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

class AgentBusyError extends Error {
  constructor() {
    super("agent_busy");
  }
}

function isUniqueViolation(error: unknown): boolean {
  return (
    typeof error === "object" &&
    error !== null &&
    "code" in error &&
    (error as { code: string }).code === "23505"
  );
}
