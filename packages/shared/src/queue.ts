import { Queue } from "bullmq";

export const RUNS_QUEUE = "runs";

/** Minimal job payload — worker loads run details from Postgres. */
export interface StartRunJob {
  runId: string;
}

/** BullMQ queue for run orchestration. */
export function createRunQueue(redisUrl: string): Queue<StartRunJob> {
  return new Queue<StartRunJob>(RUNS_QUEUE, {
    connection: { url: redisUrl },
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
