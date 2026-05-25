import { eq } from "drizzle-orm";
import type Redis from "ioredis";
import { Agent } from "@cursor/sdk";
import type { RunEvent } from "@cursimob/contracts";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { StartRunJob } from "../../api/src/lib/queue.js";
import {
  cursorKeys,
  messages,
  runEvents,
  runs,
} from "../../api/src/db/schema.js";
import type { CryptoService } from "../../api/src/modules/keys/crypto.js";
import {
  buildTerminalEvents,
  mapInteractionUpdate,
  mapSdkMessage,
} from "./lib/event-mapper.js";

type Db = ReturnType<
  typeof import("drizzle-orm/node-postgres").drizzle<
    typeof import("../../api/src/db/schema.js")
  >
>;

/** Executes a single run job against the Cursor SDK. */
export async function processRunJob(
  db: Db,
  redis: Redis,
  crypto: CryptoService,
  job: StartRunJob,
): Promise<void> {
  const keyRow = await db.query.cursorKeys.findFirst({
    where: eq(cursorKeys.userId, job.userId),
  });
  if (!keyRow?.valid) {
    await markError(db, redis, job.runId, "validation_error", "Missing key");
    return;
  }

  const apiKey = crypto.decrypt(keyRow);
  let seq = await nextSeq(db, job.runId);
  const ctx = {
    mode: job.mode,
    planBuffer: "",
    assistantBuffer: "",
  };
  let capturedUsage: Record<string, number> | undefined;

  const persist = async (event: RunEvent): Promise<void> => {
    seq += 1;
    await db.insert(runEvents).values({
      runId: job.runId,
      seq,
      type: event.type,
      payload: event,
    });
    const envelope = runEventEnvelopeSchema.parse({ seq, event });
    await redis.publish(`run:${job.runId}`, JSON.stringify(envelope));
  };

  await db
    .update(runs)
    .set({ status: "running" })
    .where(eq(runs.id, job.runId));
  await persist({ type: "status", state: "running", mode: job.mode as "agent" | "plan" });

  const cancelSub = redis.duplicate();
  await cancelSub.subscribe(`run:${job.runId}:cancel`);

  try {
    const agent = await Agent.resume(job.cursorAgentId, { apiKey });
    const run = await agent.send(job.prompt, {
      model: job.model ? { id: job.model, params: job.params } : undefined,
      mode: job.mode as "agent" | "plan",
      onDelta: async ({ update }) => {
        const u = update as unknown as Record<string, unknown>;
        for (const event of mapInteractionUpdate(u, ctx)) {
          if (event.type === "usage") {
            capturedUsage = {
              inputTokens: event.tokensIn ?? 0,
              outputTokens: event.tokensOut ?? 0,
              cacheReadTokens: event.cacheReadTokens ?? 0,
              cacheWriteTokens: event.cacheWriteTokens ?? 0,
            };
          }
          await persist(event);
        }
      },
    });

    await db
      .update(runs)
      .set({ cursorRunId: run.id })
      .where(eq(runs.id, job.runId));

    const streamTask = (async () => {
      for await (const event of run.stream()) {
        const mapped = mapSdkMessage(
          event as unknown as Record<string, unknown>,
          ctx,
        );
        for (const e of mapped) {
          await persist(e);
        }
      }
    })();

    const cancelTask = new Promise<void>((resolve) => {
      cancelSub.on("message", () => {
        void run.cancel().finally(resolve);
      });
    });

    await Promise.race([streamTask, cancelTask]);
    const result = await run.wait();

    const git = result.git as
      | { branches?: Array<{ branch?: string; prUrl?: string }> }
      | undefined;
    const prBranch = git?.branches?.find((b) => b.prUrl);
    await db
      .update(runs)
      .set({
        status: result.status === "error" ? "error" : "done",
        finishedAt: new Date(),
        durationMs: result.durationMs,
        prUrl: prBranch?.prUrl ?? null,
        prBranch: prBranch?.branch ?? null,
        usage: capturedUsage ?? null,
      })
      .where(eq(runs.id, job.runId));

    if (ctx.assistantBuffer) {
      await db.insert(messages).values({
        id: cryptoRandomId(),
        runId: job.runId,
        role: "assistant",
        content: ctx.assistantBuffer,
      });
    }

    for (const event of buildTerminalEvents({
      mode: job.mode,
      planBuffer: ctx.planBuffer,
      git,
      usage: capturedUsage,
    })) {
      await persist(event);
    }

    await persist({
      type: "status",
      state: result.status === "error" ? "error" : "done",
    });
  } catch (error) {
    const err = error as { name?: string; code?: string; message?: string; provider?: string; helpUrl?: string };
    if (err.name === "AgentBusyError" || err.code === "agent_busy") {
      await markError(db, redis, job.runId, "agent_busy", err.message ?? "busy");
      return;
    }
    if (err.name === "IntegrationNotConnectedError") {
      await markError(db, redis, job.runId, "integration_not_connected", err.message ?? "not connected", {
        provider: err.provider,
        helpUrl: err.helpUrl,
      });
      return;
    }
    await markError(db, redis, job.runId, "internal_error", err.message ?? "failed");
  } finally {
    cancelSub.disconnect();
  }
}

async function nextSeq(db: Db, runId: string): Promise<number> {
  const rows = await db.query.runEvents.findMany({
    where: eq(runEvents.runId, runId),
    orderBy: (e, { desc }) => [desc(e.seq)],
    limit: 1,
  });
  return rows[0]?.seq ?? 0;
}

async function markError(
  db: Db,
  redis: Redis,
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

function cryptoRandomId(): string {
  return crypto.randomUUID();
}
