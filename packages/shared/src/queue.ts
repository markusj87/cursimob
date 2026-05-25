import { Queue } from "bullmq";
import type { ConnectionOptions } from "node:tls";

export const RUNS_QUEUE = "runs";

export interface RunImagePayload {
  data: string;
  mimeType: string;
}

/** Job payload — run metadata from Postgres; images stay ephemeral in the queue. */
export interface StartRunJob {
  runId: string;
  images?: RunImagePayload[];
}

/** BullMQ queue for run orchestration. */
export function createRunQueue(
  redisUrl: string,
  tls?: ConnectionOptions,
): Queue<StartRunJob> {
  return new Queue<StartRunJob>(RUNS_QUEUE, {
    connection: tls ? { url: redisUrl, tls } : { url: redisUrl },
    defaultJobOptions: {
      attempts: 3,
      backoff: { type: "exponential", delay: 2000 },
      removeOnComplete: 100,
      removeOnFail: 500,
    },
  });
}

/** Removes a queued run job if it has not started yet. */
export async function removeRunJob(
  queue: Queue<StartRunJob>,
  runId: string,
): Promise<void> {
  const job = await queue.getJob(runId);
  if (job) {
    await job.remove();
  }
}
