import { Worker } from "bullmq";
import { sql } from "drizzle-orm";
import Fastify from "fastify";
import { Redis } from "ioredis";
import { createDb } from "@cursimob/db";
import { CursorService } from "@cursimob/cursor";
import {
  CryptoService,
  RUNS_QUEUE,
  postgresSslOption,
  redisTlsOption,
  type StartRunJob,
} from "@cursimob/shared";
import { loadWorkerConfig, toTlsEnv } from "./config.js";
import { log } from "./logger.js";
import {
  processRunJob,
  purgeOldRunEvents,
  reconcileStaleRuns,
} from "./run-processor.js";
import {
  recordWorkerJobCompleted,
  recordWorkerJobFailed,
  renderWorkerPrometheusMetrics,
} from "./metrics.js";

async function main(): Promise<void> {
  const config = loadWorkerConfig();
  const tlsEnv = toTlsEnv(config);
  const db = createDb(config.DATABASE_URL, {
    ssl: postgresSslOption(tlsEnv),
    max: config.DATABASE_POOL_MAX,
  });
  const redisTls = redisTlsOption(tlsEnv);
  const redis = new Redis(config.REDIS_URL, {
    maxRetriesPerRequest: null,
    ...(redisTls ? { tls: redisTls } : {}),
  });
  redis.on("error", (err: Error) => {
    log("warn", "Redis connection error", { error: err.message });
  });
  const crypto = CryptoService.fromEnv(config.KEY_ENCRYPTION_KEY);
  const cursor = new CursorService(crypto);

  void reconcileStaleRuns(db, redis, cursor).catch((err: unknown) => {
    log("error", "Initial stale run reconciliation failed", {
      error: err instanceof Error ? err.message : String(err),
    });
  });
  setInterval(() => {
    void reconcileStaleRuns(db, redis, cursor).catch((err: unknown) => {
      log("error", "Stale run reconciliation failed", {
        error: err instanceof Error ? err.message : String(err),
      });
    });
  }, 5 * 60_000);

  setInterval(() => {
    void purgeOldRunEvents(db, config.RUN_EVENTS_RETENTION_DAYS).catch(
      (err: unknown) => {
        log("error", "Run event retention purge failed", {
          error: err instanceof Error ? err.message : String(err),
        });
      },
    );
  }, 24 * 60 * 60_000);

  const worker = new Worker<StartRunJob>(
    RUNS_QUEUE,
    async (job) => {
      await processRunJob(db, redis, crypto, cursor, job.data);
    },
    {
      connection: redisTls
        ? { url: config.REDIS_URL, tls: redisTls }
        : { url: config.REDIS_URL },
      concurrency: config.WORKER_CONCURRENCY,
    },
  );

  worker.on("completed", () => {
    recordWorkerJobCompleted();
  });

  worker.on("failed", (job, err) => {
    recordWorkerJobFailed();
    log("error", "Run job failed", { jobId: job?.id, error: err.message });
  });

  const health = Fastify({ logger: false });
  health.get("/healthz", async () => ({ status: "ok" }));
  health.get("/metrics", async (_req, reply) => {
    reply.header("Content-Type", "text/plain; version=0.0.4; charset=utf-8");
    return renderWorkerPrometheusMetrics();
  });
  health.get("/readyz", async (_req, reply) => {
    try {
      await redis.ping();
      await db.execute(sql`SELECT 1`);
      return { status: "ready" };
    } catch {
      return reply.status(503).send({ status: "not_ready" });
    }
  });

  const maxAttempts = 15;
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      await health.listen({ port: config.HEALTH_PORT, host: "0.0.0.0" });
      break;
    } catch (err) {
      const code = (err as NodeJS.ErrnoException).code;
      if (code !== "EADDRINUSE" || attempt === maxAttempts) {
        throw err;
      }
      log("warn", "Worker health port busy after reload, retrying", {
        port: config.HEALTH_PORT,
        attempt,
      });
      await new Promise((resolve) => setTimeout(resolve, 400 * attempt));
    }
  }

  const shutdown = async (signal: string) => {
    log("info", "Shutting down worker", { signal });
    await worker.close(true);
    await health.close();
    await redis.quit();
    process.exit(0);
  };
  process.on("SIGTERM", () => void shutdown("SIGTERM"));
  process.on("SIGINT", () => void shutdown("SIGINT"));

  log("info", "Worker started", {
    queue: RUNS_QUEUE,
    healthPort: config.HEALTH_PORT,
  });
}

main().catch((err: unknown) => {
  log("error", "Worker startup failed", {
    error: err instanceof Error ? err.message : String(err),
  });
  process.exit(1);
});
