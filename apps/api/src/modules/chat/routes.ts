import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import {
  MAX_IDEMPOTENCY_KEY_LENGTH,
  startRunSchema,
} from "../auth/schema.js";
import { uuidParamSchema } from "../../lib/route-params.js";
import { runs } from "../../db/schema.js";
import { eq } from "drizzle-orm";
import { ChatService } from "./service.js";

/** Prompt runs against cloud agents. */
export async function registerChatRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const service = new ChatService(deps);
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.post(
    "/v1/agents/:id/runs",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema, body: startRunSchema },
      config: { rateLimit: { max: 20, timeWindow: "1 minute" } },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const idempotencyKey = request.headers["idempotency-key"];
      if (typeof idempotencyKey !== "string" || !idempotencyKey) {
        return sendError(reply, 400, {
          code: "validation_error",
          message: "Idempotency-Key header is required",
          retryable: false,
        });
      }
      if (idempotencyKey.length > MAX_IDEMPOTENCY_KEY_LENGTH) {
        return sendError(reply, 400, {
          code: "validation_error",
          message: "Idempotency-Key is too long",
          retryable: false,
        });
      }
      const { id: agentId } = request.params;
      const result = await service.startRun({
        userId: request.userId,
        agentId,
        idempotencyKey,
        requestId: request.id,
        ...request.body,
      });
      if (!result.ok) {
        const status =
          result.code === "agent_busy"
            ? 409
            : result.code === "not_found"
              ? 404
              : 400;
        return sendError(reply, status, {
          code: result.code,
          message: result.message,
          retryable: false,
          details: result.details,
        });
      }
      const row = await deps.db.query.runs.findFirst({
        where: eq(runs.id, result.runId),
      });
      if (!row) {
        return sendError(reply, 500, {
          code: "internal_error",
          message: "Run not found after create",
          retryable: false,
        });
      }
      return reply.status(201).send({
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
      });
    },
  );
}
