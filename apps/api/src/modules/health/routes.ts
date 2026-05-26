import type { FastifyInstance } from "fastify";
import { sql } from "drizzle-orm";
import type { Redis as RedisClient } from "ioredis";
import type { Database } from "../../db/index.js";
import { renderPrometheusMetrics } from "../../lib/metrics.js";

/** Registers liveness and readiness probes. */
export async function registerHealthRoutes(
  app: FastifyInstance,
  deps: { db: Database; redis: RedisClient },
): Promise<void> {
  app.get("/healthz", async () => ({ status: "ok" }));

  app.get("/metrics", async (_req, reply) => {
    reply.header("Content-Type", "text/plain; version=0.0.4; charset=utf-8");
    return renderPrometheusMetrics();
  });

  app.get("/readyz", async (_req, reply) => {
    try {
      await deps.db.execute(sql`SELECT 1`);
      await deps.redis.ping();
      return { status: "ready" };
    } catch {
      return reply.status(503).send({ status: "not_ready" });
    }
  });
}
