import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { and, eq, gt, desc } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { removeRunJob } from "../../lib/queue.js";
import { finalizeCancelledRun } from "../../lib/run-finalize.js";
import { afterSeqQuerySchema, uuidParamSchema } from "../../lib/route-params.js";
import { runs, runEvents, agents } from "../../db/schema.js";

const CANCELLABLE = ["queued", "running", "cancelling"];
const TERMINAL = ["done", "error"];

/** Run read, cancel, and event replay endpoints. */
export async function registerRunsRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.get(
    "/v1/agents/:id/runs",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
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

  r.get(
    "/v1/runs/:id",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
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

  r.post(
    "/v1/runs/:id/cancel",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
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
      if (TERMINAL.includes(row.status)) {
        return sendError(reply, 409, {
          code: "conflict",
          message: "Run is already finished",
          retryable: false,
        });
      }
      if (!CANCELLABLE.includes(row.status)) {
        return sendError(reply, 409, {
          code: "conflict",
          message: "Run cannot be cancelled",
          retryable: false,
        });
      }
      await deps.db
        .update(runs)
        .set({ status: "cancelling" })
        .where(eq(runs.id, id));
      await deps.redis.publish(`run:${id}:cancel`, "1");

      if (row.status === "queued") {
        await removeRunJob(deps.runQueue, id);
        await finalizeCancelledRun(deps, id, row.mode);
        return reply.status(204).send();
      }

      if (row.cursorRunId) {
        const agent = await deps.db.query.agents.findFirst({
          where: eq(agents.id, row.agentId),
        });
        if (agent) {
          void deps.cursor
            .withUserKey(deps.db, request.userId, async (apiKey) => {
              return deps.cursor.cancelRun(
                apiKey,
                agent.cursorAgentId,
                row.cursorRunId!,
              );
            })
            .catch(() => {
              // Worker may still cancel in-process; reconcile handles stale runs.
            });
        }
      }

      return reply.status(204).send();
    },
  );

  r.get(
    "/v1/runs/:id/events",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema, querystring: afterSeqQuerySchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const afterSeq = request.query.afterSeq ?? 0;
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
