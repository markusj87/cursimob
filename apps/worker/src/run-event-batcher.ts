import type { Redis as RedisClient } from "ioredis";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { RunEvent } from "@cursimob/contracts";
import { usageTokensFromRunEvent } from "@cursimob/shared";
import type { Database } from "@cursimob/db";
import { runEvents, runs } from "@cursimob/db";
import { eq } from "drizzle-orm";
import { allocateRunEventSeq } from "./run-event-seq.js";
import { recordWorkerEventsPublished } from "./metrics.js";

const FLUSH_BATCH_SIZE = 8;
const FLUSH_INTERVAL_MS = 50;

const INTERACTIVE_EVENT_TYPES = new Set([
  "status",
  "thinking",
  "message",
  "tool_call",
  "error",
  "plan",
  "file_diff",
  "pull_request",
]);

interface PendingUsage {
  inputTokens: number;
  outputTokens: number;
  cacheReadTokens?: number;
  cacheWriteTokens?: number;
}

/** Buffers run events and flushes inserts + Redis publishes in batches. */
export class RunEventBatcher {
  private buffer: RunEvent[] = [];
  private flushPromise: Promise<void> | null = null;
  private flushTimer: ReturnType<typeof setTimeout> | null = null;
  private closed = false;

  constructor(
    private readonly db: Database,
    private readonly redis: RedisClient,
    private readonly runId: string,
  ) {}

  async persist(event: RunEvent): Promise<void> {
    if (this.closed) {
      throw new Error("RunEventBatcher is closed");
    }
    this.buffer.push(event);
    if (
      INTERACTIVE_EVENT_TYPES.has(event.type) ||
      this.buffer.length >= FLUSH_BATCH_SIZE
    ) {
      await this.flush();
      return;
    }
    if (!this.flushTimer) {
      this.flushTimer = setTimeout(() => {
        void this.flush().catch(() => {
          // Errors propagate through the next persist/flush call.
        });
      }, FLUSH_INTERVAL_MS);
    }
  }

  async flush(): Promise<void> {
    if (this.flushTimer) {
      clearTimeout(this.flushTimer);
      this.flushTimer = null;
    }
    if (this.flushPromise) {
      await this.flushPromise;
    }
    if (this.buffer.length === 0) {
      return;
    }

    const batch = this.buffer.splice(0);
    this.flushPromise = this.flushBatch(batch);
    try {
      await this.flushPromise;
    } finally {
      this.flushPromise = null;
      if (this.buffer.length > 0) {
        await this.flush();
      }
    }
  }

  async close(): Promise<void> {
    this.closed = true;
    await this.flush();
  }

  private async flushBatch(batch: RunEvent[]): Promise<void> {
    const pipeline = this.redis.pipeline();
    let latestUsage: PendingUsage | null = null;

    await this.db.transaction(async (tx) => {
      for (const event of batch) {
        const seq = await allocateRunEventSeq(tx as unknown as Database, this.runId);
        await tx.insert(runEvents).values({
          runId: this.runId,
          seq,
          type: event.type,
          payload: event,
        });
        pipeline.publish(
          `run:${this.runId}`,
          JSON.stringify(runEventEnvelopeSchema.parse({ seq, event })),
        );
        if (event.type === "usage") {
          const normalized = usageTokensFromRunEvent(event);
          if (normalized) {
            latestUsage = {
              inputTokens: normalized.inputTokens,
              outputTokens: normalized.outputTokens,
              ...(normalized.cacheReadTokens != null
                ? { cacheReadTokens: normalized.cacheReadTokens }
                : {}),
              ...(normalized.cacheWriteTokens != null
                ? { cacheWriteTokens: normalized.cacheWriteTokens }
                : {}),
            };
          }
        }
      }

      if (latestUsage) {
        await tx
          .update(runs)
          .set({ usage: latestUsage as unknown as Record<string, number> })
          .where(eq(runs.id, this.runId));
      }
    });

    await pipeline.exec();
    recordWorkerEventsPublished(batch.length);
  }
}
