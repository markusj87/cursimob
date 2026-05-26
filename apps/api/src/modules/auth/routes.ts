import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import type { AppDeps } from "../../app.js";
import {
  requireAuth,
  sendError,
  type JwtPayload,
} from "../../lib/auth-middleware.js";
import { AuthService } from "./service.js";
import { createPasswordResetMailer } from "./password-reset-mailer.js";
import { loginSchema, refreshSchema, registerSchema, forgotPasswordSchema, resetPasswordSchema } from "./schema.js";

/** App-level account registration and session management. */
export async function registerAuthRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const service = new AuthService(
    deps.db,
    deps.config,
    deps.passwordResetMailer ?? createPasswordResetMailer(),
  );
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.post(
    "/v1/auth/register",
    {
      config: { rateLimit: { max: 5, timeWindow: "15 minutes" } },
      schema: { body: registerSchema },
    },
    async (request, reply) => {
      try {
        const { userId } = await service.register(request.body);
        const user = await deps.db.query.users.findFirst({
          where: (u, { eq }) => eq(u.id, userId),
        });
        if (!user) {
          return sendError(reply, 500, {
            code: "internal_error",
            message: "Registration failed",
            retryable: false,
          });
        }
        const tokens = await service.issueTokens(user.id, user.email);
        const accessToken = await reply.jwtSign(
          { sub: user.id, email: user.email } satisfies JwtPayload,
          { expiresIn: deps.config.JWT_ACCESS_TTL_SECONDS },
        );
        return reply.status(201).send({
          accessToken,
          refreshToken: tokens.refreshToken,
          expiresIn: tokens.expiresIn,
        });
      } catch {
        return sendError(reply, 409, {
          code: "conflict",
          message: "Unable to create account",
          retryable: false,
        });
      }
    },
  );

  r.post(
    "/v1/auth/login",
    {
      config: { rateLimit: { max: 10, timeWindow: "15 minutes" } },
      schema: { body: loginSchema },
    },
    async (request, reply) => {
      const result = await service.login({
        ...request.body,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      if (!result.ok) {
        return sendError(reply, 401, {
          code: "unauthorized",
          message: "Invalid email or password",
          retryable: false,
        });
      }
      const tokens = await service.issueTokens(result.userId, result.email);
      const accessToken = await reply.jwtSign(
        { sub: result.userId, email: result.email } satisfies JwtPayload,
        { expiresIn: deps.config.JWT_ACCESS_TTL_SECONDS },
      );
      return {
        accessToken,
        refreshToken: tokens.refreshToken,
        expiresIn: tokens.expiresIn,
      };
    },
  );

  r.post(
    "/v1/auth/refresh",
    {
      config: { rateLimit: { max: 20, timeWindow: "15 minutes" } },
      schema: { body: refreshSchema },
    },
    async (request, reply) => {
      const rotated = await service.rotateRefresh({
        ...request.body,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      if (!rotated) {
        return sendError(reply, 401, {
          code: "unauthorized",
          message: "Invalid refresh token",
          retryable: false,
        });
      }
      const accessToken = await reply.jwtSign(
        { sub: rotated.userId, email: rotated.email } satisfies JwtPayload,
        { expiresIn: deps.config.JWT_ACCESS_TTL_SECONDS },
      );
      return {
        accessToken,
        refreshToken: rotated.newRefresh,
        expiresIn: deps.config.JWT_ACCESS_TTL_SECONDS,
      };
    },
  );

  r.post(
    "/v1/auth/forgot-password",
    {
      config: { rateLimit: { max: 5, timeWindow: "15 minutes" } },
      schema: { body: forgotPasswordSchema },
    },
    async (request, reply) => {
      await service.requestPasswordReset({
        ...request.body,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      return reply.status(202).send({ accepted: true });
    },
  );

  r.post(
    "/v1/auth/reset-password",
    {
      config: { rateLimit: { max: 10, timeWindow: "15 minutes" } },
      schema: { body: resetPasswordSchema },
    },
    async (request, reply) => {
      const result = await service.resetPassword({
        ...request.body,
        ip: request.ip,
        userAgent: request.headers["user-agent"],
      });
      if (!result.ok) {
        return sendError(reply, 400, {
          code: "validation_error",
          message: "Invalid or expired reset token",
          retryable: false,
        });
      }
      return reply.status(204).send();
    },
  );

  r.post(
    "/v1/auth/logout",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (request.userId) {
        await service.revokeAll(request.userId);
      }
      return reply.status(204).send();
    },
  );
}
