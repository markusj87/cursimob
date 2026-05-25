import type { FastifyInstance } from "fastify";
import { and, eq, gt, desc } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { runs, runEvents, agents } from "../../db/schema.js";

/** Run read, cancel, and event replay endpoints. */
export async function registerRunsRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  app.get(
    "/v1/agents/:id/runs",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const agent = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!agent) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      const rows = await deps.db.query.runs.findMany({
        where: eq(runs.agentId, id),
        orderBy: [desc(runs.createdAt)],
        limit: 50,
      });
      return { items: rows.map(formatRunSummary) };
    },
  );

  app.get(
    "/v1/runs/:id",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const row = await deps.db.query.runs.findFirst({
        where: and(eq(runs.id, id), eq(runs.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Run not found",
          retryable: false,
        });
      }
      return {
        ...formatRunSummary(row),
        prompt: row.prompt,
        errorCode: row.errorCode,
        errorPayload: row.errorPayload,
      };
    },
  );

  app.post(
    "/v1/runs/:id/cancel",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const row = await deps.db.query.runs.findFirst({
        where: and(eq(runs.id, id), eq(runs.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Run not found",
          retryable: false,
        });
      }
      await deps.db
        .update(runs)
        .set({ status: "cancelling" })
        .where(eq(runs.id, id));
      await deps.redis.publish(`run:${id}:cancel`, "1");
      return reply.status(202).send({ status: "cancelling" });
    },
  );

  app.get(
    "/v1/runs/:id/events",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params as { id: string };
      const afterSeq = Number(
        (request.query as { afterSeq?: string }).afterSeq ?? 0,
      );
      const row = await deps.db.query.runs.findFirst({
        where: and(eq(runs.id, id), eq(runs.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Run not found",
          retryable: false,
        });
      }
      const events = await deps.db.query.runEvents.findMany({
        where: and(eq(runEvents.runId, id), gt(runEvents.seq, afterSeq)),
        orderBy: [runEvents.seq],
      });
      return {
        items: events.map((e) => ({
          seq: e.seq,
          event: e.payload,
        })),
      };
    },
  );
}

function formatRunSummary(row: typeof runs.$inferSelect) {
  return {
    id: row.id,
    agentId: row.agentId,
    status: row.status,
    model: row.model,
    mode: row.mode,
    prUrl: row.prUrl,
    prBranch: row.prBranch,
    usage: row.usage,
    durationMs: row.durationMs,
    createdAt: row.createdAt.toISOString(),
    finishedAt: row.finishedAt?.toISOString() ?? null,
  };
}
