import { Worker } from "bullmq";
import Redis from "ioredis";
import { drizzle } from "drizzle-orm/node-postgres";
import pg from "pg";
import * as schema from "../../api/src/db/schema.js";
import { RUNS_QUEUE, type StartRunJob } from "../../api/src/lib/queue.js";
import { CryptoService } from "../../api/src/modules/keys/crypto.js";
import { processRunJob } from "./run-processor.js";

const DATABASE_URL =
  process.env["DATABASE_URL"] ??
  "postgresql://cursimob:cursimob@localhost:5432/cursimob";
const REDIS_URL = process.env["REDIS_URL"] ?? "redis://localhost:6379";
const KEY_ENCRYPTION_KEY =
  process.env["KEY_ENCRYPTION_KEY"] ?? "dev-master-key-32-bytes-minimum!!";

async function main(): Promise<void> {
  const pool = new pg.Pool({ connectionString: DATABASE_URL });
  const db = drizzle(pool, { schema });
  const redis = new Redis(REDIS_URL);
  const crypto = CryptoService.fromEnv(KEY_ENCRYPTION_KEY);

  const worker = new Worker<StartRunJob>(
    RUNS_QUEUE,
    async (job) => {
      await processRunJob(db, redis, crypto, job.data);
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
