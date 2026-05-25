import { eq } from "drizzle-orm";
import type { Redis as RedisClient } from "ioredis";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { RunEvent } from "@cursimob/contracts";
import { CursorService } from "@cursimob/cursor";
import type { Database } from "@cursimob/db";
import { messages, runEvents, runs } from "@cursimob/db";
import type { CryptoService, StartRunJob } from "@cursimob/shared";
import { uuidv7 } from "uuidv7";

/** Executes a single run job via CursorService and persists events. */
export async function processRunJob(
  db: Database,
  redis: RedisClient,
  crypto: CryptoService,
  cursor: CursorService,
  job: StartRunJob,
): Promise<void> {
  let seq = await nextSeq(db, job.runId);
  let cancelRequested = false;

  const cancelSub = redis.duplicate();
  await cancelSub.subscribe(`run:${job.runId}:cancel`);
  cancelSub.on("message", () => {
    cancelRequested = true;
  });

  const persist = async (event: RunEvent): Promise<void> => {
    seq += 1;
    await db.insert(runEvents).values({
      runId: job.runId,
      seq,
      type: event.type,
      payload: event,
    });
    await redis.publish(
      `run:${job.runId}`,
      JSON.stringify(runEventEnvelopeSchema.parse({ seq, event })),
    );
  };

  await db
    .update(runs)
    .set({ status: "running", startedAt: new Date() })
    .where(eq(runs.id, job.runId));
  await persist({
    type: "status",
    state: "running",
    mode: job.mode as "agent" | "plan",
  });

  const keyResult = await cursor.withUserKey(db, job.userId, async (apiKey) => {
    const result = await cursor.startRun({
      apiKey,
      cursorAgentId: job.cursorAgentId,
      prompt: job.prompt,
      model: job.model,
      params: job.params,
      mode: job.mode as "agent" | "plan",
      onEvent: persist,
      onCursorRunId: async (cursorRunId) => {
        await db
          .update(runs)
          .set({ cursorRunId })
          .where(eq(runs.id, job.runId));
      },
      shouldCancel: async () => cancelRequested,
    });
    if (!result.ok) {
      throw result.error;
    }
    return result.value;
  });

  cancelSub.disconnect();

  if (!keyResult.ok) {
    await markError(db, redis, job.runId, keyResult.error.code, keyResult.error.message, keyResult.error.details);
    return;
  }

  const output = keyResult.value;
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
}

/** Reconciles runs stuck in running state using Cursor getRun. */
export async function reconcileStaleRuns(
  db: Database,
  cursor: CursorService,
  maxAgeMinutes = 30,
): Promise<void> {
  const cutoff = new Date(Date.now() - maxAgeMinutes * 60_000);
  const stale = await db.query.runs.findMany({
    where: (r, { and, eq, lt, isNotNull }) =>
      and(eq(r.status, "running"), lt(r.startedAt, cutoff), isNotNull(r.cursorRunId)),
    limit: 20,
  });

  for (const run of stale) {
    const agent = await db.query.agents.findFirst({
      where: (a, { eq }) => eq(a.id, run.agentId),
    });
    if (!agent) {
      continue;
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
      continue;
    }
    const terminal = ["finished", "error", "cancelled"].includes(status.value.status);
    if (terminal) {
      await db
        .update(runs)
        .set({ status: "done", finishedAt: new Date() })
        .where(eq(runs.id, run.id));
    }
  }
}

async function nextSeq(db: Database, runId: string): Promise<number> {
  const rows = await db.query.runEvents.findMany({
    where: eq(runEvents.runId, runId),
    orderBy: (e, { desc }) => [desc(e.seq)],
    limit: 1,
  });
  return rows[0]?.seq ?? 0;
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
    retryable: false,
    provider: details?.["provider"] as string | undefined,
    helpUrl: details?.["helpUrl"] as string | undefined,
  };
  const seq = (await nextSeq(db, runId)) + 1;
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
