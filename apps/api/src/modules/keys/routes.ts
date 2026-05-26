import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { putKeySchema } from "../auth/schema.js";
import { KeysService } from "./service.js";

/** Cursor API key storage and masked read-back. */
export async function registerKeysRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const service = new KeysService(deps.db, deps.crypto, deps.cursor);
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.put(
    "/v1/me/cursor-key",
    {
      preHandler: requireAuth,
      config: { rateLimit: { max: 5, timeWindow: "15 minutes" } },
      schema: { body: putKeySchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const result = await service.saveKey({
        userId: request.userId,
        cursorApiKey: request.body.cursorApiKey,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      if (!result.ok) {
        return sendError(reply, 401, {
          code: result.code,
          message: result.message,
          retryable: false,
        });
      }
      return {
        maskedSuffix: result.maskedSuffix,
        valid: result.valid,
        validatedAt: result.validatedAt.toISOString(),
      };
    },
  );

  r.get(
    "/v1/me/cursor-key",
    { preHandler: requireAuth },
    async (request) => {
      if (!request.userId) {
        return { maskedSuffix: "", valid: false, validatedAt: null };
      }
      const status = await service.getStatus(request.userId);
      return {
        ...status,
        validatedAt: status.validatedAt?.toISOString() ?? null,
      };
    },
  );

  r.delete(
    "/v1/me/cursor-key",
    {
      preHandler: requireAuth,
      config: { rateLimit: { max: 10, timeWindow: "15 minutes" } },
    },
    async (request, reply) => {
      if (!request.userId) {
        return reply.status(401).send();
      }
      await service.deleteKey({
        userId: request.userId,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      return reply.status(204).send();
    },
  );
}
