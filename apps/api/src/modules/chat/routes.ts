import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { startRunSchema } from "../auth/schema.js";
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
      schema: { body: startRunSchema },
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
      const { id } = request.params as { id: string };
      const result = await service.startRun({
        userId: request.userId,
        agentId: id,
        idempotencyKey,
        ...request.body,
      });
      if (!result.ok) {
        const status = result.code === "agent_busy" ? 409 : 400;
        return sendError(reply, status, {
          code: result.code,
          message: result.message,
          retryable: false,
          details: result.details,
        });
      }
      return reply.status(201).send({ id: result.runId, runId: result.runId });
    },
  );
}
