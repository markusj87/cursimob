import { Worker } from "bullmq";
import { Redis } from "ioredis";
import { createDb } from "@cursimob/db";
import { CursorService } from "@cursimob/cursor";
import { CryptoService, RUNS_QUEUE, type StartRunJob } from "@cursimob/shared";
import { processRunJob, reconcileStaleRuns } from "./run-processor.js";

const DATABASE_URL =
  process.env["DATABASE_URL"] ??
  "postgresql://cursimob:cursimob@localhost:5432/cursimob";
const REDIS_URL = process.env["REDIS_URL"] ?? "redis://localhost:6379";
const KEY_ENCRYPTION_KEY =
  process.env["KEY_ENCRYPTION_KEY"] ?? "dev-master-key-32-bytes-minimum!!";

async function main(): Promise<void> {
  const db = createDb(DATABASE_URL);
  const redis = new Redis(REDIS_URL);
  const crypto = CryptoService.fromEnv(KEY_ENCRYPTION_KEY);
  const cursor = new CursorService(crypto);

  setInterval(() => {
    void reconcileStaleRuns(db, cursor).catch((err: unknown) => {
      console.error("Stale run reconciliation failed", err);
    });
  }, 5 * 60_000);

  const worker = new Worker<StartRunJob>(
    RUNS_QUEUE,
    async (job) => {
      await processRunJob(db, redis, crypto, cursor, job.data);
    },
    { connection: { url: REDIS_URL }, concurrency: 5 },
  );

  worker.on("failed", (job, err) => {
    console.error("Run job failed", job?.id, err.message);
  });

  console.log("Worker listening on queue:", RUNS_QUEUE);
}

main().catch((err: unknown) => {
  console.error(err);
  process.exit(1);
});
