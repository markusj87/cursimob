import Fastify from "fastify";
import { randomUUID } from "node:crypto";
import cors from "@fastify/cors";
import helmet from "@fastify/helmet";
import rateLimit from "@fastify/rate-limit";
import jwt from "@fastify/jwt";
import websocket from "@fastify/websocket";
import {
  serializerCompiler,
  validatorCompiler,
  type ZodTypeProvider,
} from "fastify-type-provider-zod";
import type { Redis as RedisClient } from "ioredis";
import { redactForLog } from "@cursimob/shared";
import { loadConfig, toTlsEnv, type AppConfig } from "./config.js";
import { createDb, type Database } from "./db/index.js";
import {
  createRedisClient,
  closeRedisClient,
  databaseSslFromConfig,
  redisTlsFromConfig,
} from "./lib/redis.js";
import { registerHealthRoutes } from "./modules/health/routes.js";
import { registerAuthRoutes } from "./modules/auth/routes.js";
import { registerKeysRoutes } from "./modules/keys/routes.js";
import { registerMeRoutes } from "./modules/me/routes.js";
import { registerAgentsRoutes } from "./modules/agents/routes.js";
import { registerReposRoutes } from "./modules/repos/routes.js";
import { registerChatRoutes } from "./modules/chat/routes.js";
import { registerRunsRoutes } from "./modules/runs/routes.js";
import { registerUsageRoutes } from "./modules/usage/routes.js";
import { registerStreamRoutes } from "./modules/stream/routes.js";
import { registerSkillsRoutes } from "./modules/skills/routes.js";
import type { PasswordResetMailer } from "./modules/auth/password-reset-mailer.js";
import { CursorService } from "@cursimob/cursor";
import { CryptoService } from "@cursimob/shared";
import { createRunQueue } from "./lib/queue.js";
import { RunEventPublisher } from "./lib/run-events.js";
import { recordHttpError, recordHttpRequest } from "./lib/metrics.js";

export interface AppDeps {
  config: AppConfig;
  db: Database;
  redis: RedisClient;
  cursor: CursorService;
  crypto: CryptoService;
  runQueue: ReturnType<typeof createRunQueue>;
  publisher: RunEventPublisher;
  passwordResetMailer?: PasswordResetMailer;
}

/** Builds the Fastify application with all plugins and routes. */
export async function buildApp(deps?: Partial<AppDeps>) {
  const config = deps?.config ?? loadConfig();
  const tlsEnv = toTlsEnv(config);
  const db =
    deps?.db ??
    createDb(config.DATABASE_URL, {
      ssl: databaseSslFromConfig(tlsEnv),
      max: config.DATABASE_POOL_MAX,
    });

  const app = Fastify({
    bodyLimit: config.BODY_LIMIT_BYTES,
    requestIdHeader: "x-request-id",
    genReqId: (req) => {
      const incoming = req.headers["x-request-id"];
      if (typeof incoming === "string" && incoming.trim()) {
        return incoming.trim();
      }
      return randomUUID();
    },
    logger: {
      level: config.NODE_ENV === "production" ? "info" : "debug",
      redact: {
        paths: [
          "req.headers.authorization",
          "req.headers.cookie",
          "body.password",
          "body.cursorApiKey",
          "body.refreshToken",
        ],
        censor: "[REDACTED]",
      },
      serializers: {
        req(req) {
          return redactForLog({
            method: req.method,
            url: req.url,
            hostname: req.hostname,
          }) as Record<string, unknown>;
        },
      },
    },
  }).withTypeProvider<ZodTypeProvider>();

  const redis =
    deps?.redis ??
    createRedisClient(
      config.REDIS_URL,
      app.log,
      redisTlsFromConfig(tlsEnv),
    );

  const crypto = deps?.crypto ?? CryptoService.fromEnv(config.KEY_ENCRYPTION_KEY);
  const cursor = deps?.cursor ?? new CursorService(crypto);
  const runQueue =
    deps?.runQueue ??
    createRunQueue(config.REDIS_URL, redisTlsFromConfig(tlsEnv));
  const publisher = deps?.publisher ?? new RunEventPublisher(redis);

  app.setValidatorCompiler(validatorCompiler);
  app.setSerializerCompiler(serializerCompiler);

  app.addHook("onRequest", async () => {
    recordHttpRequest();
  });

  app.addHook("onResponse", async (_request, reply) => {
    if (reply.statusCode >= 500) {
      recordHttpError();
    }
  });

  app.addHook("onSend", async (request, reply) => {
    reply.header("X-Request-Id", request.id);
  });

  await app.register(helmet, { global: true });
  await app.register(cors, {
    origin: config.CORS_ORIGINS.split(",").map((o) => o.trim()),
    credentials: true,
  });
  await app.register(rateLimit, {
    max: 100,
    timeWindow: "1 minute",
  });
  await app.register(jwt, { secret: config.JWT_SECRET });
  await app.register(websocket);

  const fullDeps: AppDeps = {
    config,
    db,
    redis,
    cursor,
    crypto,
    runQueue,
    publisher,
    passwordResetMailer: deps?.passwordResetMailer,
  };

  app.decorate("deps", fullDeps);

  await registerHealthRoutes(app, { db, redis });
  await registerAuthRoutes(app, fullDeps);
  await registerKeysRoutes(app, fullDeps);
  await registerMeRoutes(app, fullDeps);
  await registerAgentsRoutes(app, fullDeps);
  await registerReposRoutes(app, fullDeps);
  await registerChatRoutes(app, fullDeps);
  await registerRunsRoutes(app, fullDeps);
  await registerUsageRoutes(app, fullDeps);
  await registerStreamRoutes(app, fullDeps);
  await registerSkillsRoutes(app);

  app.addHook("onClose", async () => {
    await runQueue.close();
    if (deps?.redis == null) {
      await closeRedisClient(redis);
    }
  });

  app.setErrorHandler((error, _req, reply) => {
    app.log.error(error);
    const err = error as {
      statusCode?: number;
      validation?: unknown;
      code?: string;
      message?: string;
    };
    const statusCode = err.statusCode ?? 500;
    if (statusCode === 400 && err.validation) {
      return reply.status(400).send({
        code: "validation_error",
        message: "Request validation failed",
        retryable: false,
      });
    }
    reply.status(statusCode >= 400 ? statusCode : 500).send({
      code: err.code ?? "internal_error",
      message:
        statusCode >= 500
          ? "An unexpected error occurred"
          : (err.message ?? "Request failed"),
      retryable: statusCode >= 500,
    });
  });

  return app;
}

declare module "fastify" {
  interface FastifyInstance {
    deps: AppDeps;
  }
}
