import { Queue } from "bullmq";

export const RUNS_QUEUE = "runs";

export interface StartRunJob {
  runId: string;
  agentId: string;
  userId: string;
  cursorAgentId: string;
  prompt: string;
  model?: string;
  params?: Array<{ id: string; value: string }>;
  mode: string;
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
