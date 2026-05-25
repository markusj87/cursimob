import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { eq } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { users } from "../../db/schema.js";
import { AuthService } from "../auth/service.js";
import { deleteAccountSchema, patchMeSchema } from "../auth/schema.js";

const MODELS_CACHE_TTL = 300;

/** User profile, locale, theme, and onboarding progress. */
export async function registerMeRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const r = app.withTypeProvider<ZodTypeProvider>();
  const authService = new AuthService(deps.db, deps.config);

  r.get("/v1/me", { preHandler: requireAuth }, async (request, reply) => {
    if (!request.userId) {
      return;
    }
    const user = await deps.db.query.users.findFirst({
      where: eq(users.id, request.userId),
    });
    if (!user) {
      return sendError(reply, 404, {
        code: "not_found",
        message: "User not found",
        retryable: false,
      });
    }
    return {
      id: user.id,
      email: user.email,
      locale: user.locale,
      theme: user.theme,
      onboardingStep: user.onboardingStep,
    };
  });

  r.patch(
    "/v1/me",
    { preHandler: requireAuth, schema: { body: patchMeSchema } },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const [updated] = await deps.db
        .update(users)
        .set(request.body)
        .where(eq(users.id, request.userId))
        .returning();
      if (!updated) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "User not found",
          retryable: false,
        });
      }
      return {
        id: updated.id,
        email: updated.email,
        locale: updated.locale,
        theme: updated.theme,
        onboardingStep: updated.onboardingStep,
      };
    },
  );

  r.delete(
    "/v1/me",
    {
      preHandler: requireAuth,
      schema: { body: deleteAccountSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const result = await authService.deleteAccount({
        userId: request.userId,
        password: request.body.password,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      if (!result.ok) {
        return sendError(reply, 401, {
          code: "unauthorized",
          message: "Invalid password",
          retryable: false,
        });
      }
      await deps.redis.del(`models:${request.userId}`);
      return reply.status(204).send();
    },
  );

  r.get(
    "/v1/me/models",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const cacheKey = `models:${request.userId}`;
      const cached = await deps.redis.get(cacheKey);
      if (cached) {
        return JSON.parse(cached) as { items: unknown[] };
      }
      const result = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const models = await deps.cursor.listModels(apiKey);
          if (!models.ok) {
            throw models.error;
          }
          return models.value;
        },
      );
      if (!result.ok) {
        return sendError(reply, 400, {
          code: result.error.code,
          message: result.error.message,
          retryable: result.error.retryable,
        });
      }
      const payload = { items: result.value };
      await deps.redis.setex(cacheKey, MODELS_CACHE_TTL, JSON.stringify(payload));
      return payload;
    },
  );
}
