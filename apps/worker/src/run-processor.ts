import { eq, sql } from "drizzle-orm";
import type { Redis as RedisClient } from "ioredis";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { RunEvent } from "@cursimob/contracts";
import { CursorService } from "@cursimob/cursor";
import type { Database } from "@cursimob/db";
import { agents, cursorKeys, messages, runEvents, runs } from "@cursimob/db";
import type { CryptoService, Result, StartRunJob } from "@cursimob/shared";
import { err, ok } from "@cursimob/shared";
import { uuidv7 } from "uuidv7";
import { mapSdkTerminalStatus } from "./status-utils.js";
import { allocateRunEventSeq } from "./run-event-seq.js";
import { RunEventBatcher } from "./run-event-batcher.js";
import { log } from "./logger.js";
import {
  shouldDeferStartWithoutCursorRunId,
  shouldResumeExistingRun,
  shouldSkipTerminalRun,
} from "./run-processor-guards.js";

export {
  shouldDeferStartWithoutCursorRunId,
  shouldResumeExistingRun,
  shouldSkipTerminalRun,
} from "./run-processor-guards.js";

/** Executes a single run job via CursorService and persists events. */
export async function processRunJob(
  db: Database,
  redis: RedisClient,
  _crypto: CryptoService,
  cursor: CursorService,
  job: StartRunJob,
): Promise<void> {
  if (job.requestId) {
    log("info", "Processing run job", {
      runId: job.runId,
      requestId: job.requestId,
    });
  }
  const run = await db.query.runs.findFirst({
    where: eq(runs.id, job.runId),
  });
  if (!run) {
    return;
  }

  if (shouldSkipTerminalRun(run.status)) {
    return;
  }

  if (run.status === "cancelling") {
    await finalizeCancelled(db, redis, run.id, run.mode);
    return;
  }

    if (shouldResumeExistingRun(run)) {
    const agent = await db.query.agents.findFirst({
      where: eq(agents.id, run.agentId),
    });
    if (!agent) {
      return;
    }
    const sdkResult = await cursor.withUserKey(db, run.userId, async (apiKey) => {
      const result = await cursor.getRun(
        apiKey,
        agent.cursorAgentId,
        run.cursorRunId!,
      );
      if (!result.ok) {
        throw result.error;
      }
      return result.value;
    });
    if (!sdkResult.ok) {
      await markError(
        db,
        redis,
        job.runId,
        sdkResult.error.code,
        sdkResult.error.message,
        sdkResult.error.details,
      );
      return;
    }
    const mapped = mapSdkTerminalStatus(sdkResult.value.status);
    if (mapped) {
      if (mapped === "cancelled") {
        await finalizeCancelled(db, redis, job.runId, run.mode);
      } else {
        const dbStatus = mapped;
        await db
          .update(runs)
          .set({ status: dbStatus, finishedAt: new Date() })
          .where(eq(runs.id, job.runId));
        await publishStatusEvent(db, redis, job.runId, dbStatus, run.mode);
      }
      return;
    }
    // Cursor run still active — another worker instance is processing it.
    return;
  }

  if (shouldDeferStartWithoutCursorRunId(run)) {
    log("warn", "Deferring startRun until cursorRunId is persisted", {
      runId: job.runId,
      status: run.status,
    });
    return;
  }

  let cancelRequested = false;
  const cancelSub = redis.duplicate();
  cancelSub.on("error", () => {
    // Non-fatal during shutdown or reconnect races.
  });

  try {
    await cancelSub.subscribe(`run:${job.runId}:cancel`);
    cancelSub.on("message", () => {
      cancelRequested = true;
    });

    let lastCancelDbCheck = 0;
    const shouldCancel = async (): Promise<boolean> => {
      if (cancelRequested) {
        return true;
      }
      const now = Date.now();
      if (now - lastCancelDbCheck < 3_000) {
        return false;
      }
      lastCancelDbCheck = now;
      const current = await db.query.runs.findFirst({
        where: eq(runs.id, job.runId),
        columns: { status: true },
      });
      return current?.status === "cancelling";
    };

    if (await shouldCancel()) {
      await finalizeCancelled(db, redis, job.runId, run.mode);
      return;
    }

    const eventBatcher = new RunEventBatcher(db, redis, job.runId);
    try {
      const persist = async (event: RunEvent): Promise<void> => {
        await eventBatcher.persist(event);
      };

      await db
        .update(runs)
        .set({ status: "running", startedAt: new Date() })
        .where(eq(runs.id, job.runId));
      await persist({
        type: "status",
        state: "running",
        mode: run.mode as "agent" | "plan",
      });

      const agent = await db.query.agents.findFirst({
        where: eq(agents.id, run.agentId),
      });
      if (!agent) {
        await markError(
          db,
          redis,
          job.runId,
          "not_found",
          "Agent not found",
        );
        return;
      }

      const keyResult = await runWithUserApiKey(db, _crypto, run.userId, async (apiKey) => {
        const result = await cursor.startRun({
          apiKey,
          cursorAgentId: agent.cursorAgentId,
          prompt: run.prompt,
          model: run.model ?? undefined,
          params: run.params ?? undefined,
          mode: run.mode as "agent" | "plan" | "ask" | "debug",
          images: run.runInput?.images,
          skills: run.runInput?.skills,
          onEvent: persist,
          onCursorRunId: async (cursorRunId) => {
            await db
              .update(runs)
              .set({ cursorRunId })
              .where(eq(runs.id, job.runId));
          },
          shouldCancel,
          recreateAgentIfMissing: async () => {
            const recreated = await cursor.createAgent({
              apiKey,
              title: agent.title,
              repoUrl: agent.repoUrl,
              baseBranch: agent.baseBranch,
              defaultModel: agent.defaultModel,
              defaultParams: agent.defaultParams ?? undefined,
              defaultMode: agent.defaultMode as "agent" | "plan",
            });
            if (!recreated.ok) {
              return recreated;
            }
            await db
              .update(agents)
              .set({ cursorAgentId: recreated.value.cursorAgentId })
              .where(eq(agents.id, agent.id));
            return ok({
              cursorAgentId: recreated.value.cursorAgentId,
              agent: recreated.value.agent,
            });
          },
        });
        if (!result.ok) {
          throw result.error;
        }
        return result.value;
      });

      if (!keyResult.ok) {
        await markError(
          db,
          redis,
          job.runId,
          keyResult.error.code,
          keyResult.error.message,
          keyResult.error.details,
        );
        return;
      }

      const output = keyResult.value;
      if (output.status === "cancelled") {
        await finalizeCancelled(db, redis, job.runId, run.mode);
        return;
      }

      const prBranch = output.git?.branches?.find((b) => b.prUrl);
      await db
        .update(runs)
        .set({
          status: output.status === "error" ? "error" : "done",
          finishedAt: new Date(),
          durationMs: output.durationMs ?? null,
          prUrl: prBranch?.prUrl ?? null,
          prBranch: prBranch?.branch ?? null,
          usage: output.usage ?? null,
        })
        .where(eq(runs.id, job.runId));

      if (output.assistantText) {
        await db.insert(messages).values({
          id: uuidv7(),
          runId: job.runId,
          role: "assistant",
          content: output.assistantText,
        });
      }
    } finally {
      await eventBatcher.close();
    }
  } catch (error) {
    const appError = error as {
      code?: string;
      message?: string;
      details?: Record<string, unknown>;
    };
    await markError(
      db,
      redis,
      job.runId,
      appError.code ?? "internal_error",
      appError.message ?? "Run failed unexpectedly",
      appError.details,
    );
  } finally {
    try {
      await cancelSub.unsubscribe(`run:${job.runId}:cancel`);
    } catch {
      // Ignore cleanup races.
    }
    try {
      if (cancelSub.status !== "end") {
        await cancelSub.quit();
      }
    } catch {
      try {
        cancelSub.disconnect();
      } catch {
        // Ignore secondary cleanup failures.
      }
    }
  }
}

/** Reconciles runs stuck in running state using Cursor getRun. */
export async function reconcileStaleRuns(
  db: Database,
  redis: RedisClient,
  cursor: CursorService,
  maxAgeMinutes = 30,
): Promise<void> {
  const cutoff = new Date(Date.now() - maxAgeMinutes * 60_000);
  const stale = await db.query.runs.findMany({
    where: (r, { and, lt, isNotNull, inArray }) =>
      and(
        inArray(r.status, ["running", "cancelling"]),
        lt(r.startedAt, cutoff),
        isNotNull(r.cursorRunId),
      ),
    limit: 20,
  });

  const reconcileOne = async (run: (typeof stale)[number]): Promise<void> => {
    const agent = await db.query.agents.findFirst({
      where: (a, { eq }) => eq(a.id, run.agentId),
    });
    if (!agent) {
      return;
    }
    const status = await cursor.withUserKey(db, run.userId, async (apiKey) => {
      const result = await cursor.getRun(
        apiKey,
        agent.cursorAgentId,
        run.cursorRunId!,
      );
      if (!result.ok) {
        throw result.error;
      }
      return result.value;
    });
    if (!status.ok) {
      return;
    }
    const mapped = mapSdkTerminalStatus(status.value.status);
    if (!mapped) {
      return;
    }
    if (mapped === "cancelled") {
      await finalizeCancelled(db, redis, run.id, run.mode);
      return;
    }
    const dbStatus = mapped;
    await db
      .update(runs)
      .set({ status: dbStatus, finishedAt: new Date() })
      .where(eq(runs.id, run.id));
    await publishStatusEvent(db, redis, run.id, dbStatus, run.mode);
  };

  const concurrency = 3;
  for (let i = 0; i < stale.length; i += concurrency) {
    await Promise.all(stale.slice(i, i + concurrency).map(reconcileOne));
  }
}

/** Deletes run events older than retentionDays. */
export async function purgeOldRunEvents(
  db: Database,
  retentionDays: number,
): Promise<number> {
  const cutoff = new Date(Date.now() - retentionDays * 86_400_000);
  const result = await db.execute(
    sql`DELETE FROM run_events WHERE created_at < ${cutoff}`,
  );
  return Number(result.rowCount ?? 0);
}

async function finalizeCancelled(
  db: Database,
  redis: RedisClient,
  runId: string,
  mode: string,
): Promise<void> {
  await db
    .update(runs)
    .set({ status: "done", finishedAt: new Date() })
    .where(eq(runs.id, runId));
  await publishStatusEvent(db, redis, runId, "done", mode);
}

async function publishStatusEvent(
  db: Database,
  redis: RedisClient,
  runId: string,
  state: "done" | "error" | "running",
  mode: string,
): Promise<void> {
  const seq = await allocateRunEventSeq(db, runId);
  const event: RunEvent = {
    type: "status",
    state,
    mode: mode as "agent" | "plan",
  };
  await db.insert(runEvents).values({
    runId,
    seq,
    type: "status",
    payload: event,
  });
  await redis.publish(
    `run:${runId}`,
    JSON.stringify(runEventEnvelopeSchema.parse({ seq, event })),
  );
}


async function markError(
  db: Database,
  redis: RedisClient,
  runId: string,
  code: string,
  message: string,
  details?: Record<string, unknown>,
): Promise<void> {
  await db
    .update(runs)
    .set({
      status: "error",
      finishedAt: new Date(),
      errorCode: code,
      errorPayload: details ?? null,
    })
    .where(eq(runs.id, runId));
  const event: RunEvent = {
    type: "error",
    code,
    message,
    retryable:
      code === "agent_not_found" ||
      code === "rate_limited" ||
      code === "internal_error",
    provider: details?.["provider"] as string | undefined,
    helpUrl: details?.["helpUrl"] as string | undefined,
  };
  const seq = await allocateRunEventSeq(db, runId);
  await db.insert(runEvents).values({
    runId,
    seq,
    type: "error",
    payload: event,
  });
  await redis.publish(
    `run:${runId}`,
    JSON.stringify(runEventEnvelopeSchema.parse({ seq, event })),
  );
}

async function runWithUserApiKey<T>(
  db: Database,
  crypto: CryptoService,
  userId: string,
  fn: (apiKey: string) => Promise<T>,
): Promise<Result<T>> {
  const row = await db.query.cursorKeys.findFirst({
    where: eq(cursorKeys.userId, userId),
  });
  if (!row?.valid) {
    return err({
      code: "validation_error",
      message: "Cursor API key not configured",
      retryable: false,
    });
  }
  try {
    const apiKey = crypto.decrypt(row);
    return ok(await fn(apiKey));
  } catch (error) {
    const appError = error as {
      code?: string;
      message?: string;
      retryable?: boolean;
    };
    if (appError.code && appError.message) {
      return err({
        code: appError.code as "validation_error" | "internal_error",
        message: appError.message,
        retryable: appError.retryable ?? false,
      });
    }
    return err({
      code: "internal_error",
      message: "Failed to use Cursor API key",
      retryable: false,
    });
  }
}
