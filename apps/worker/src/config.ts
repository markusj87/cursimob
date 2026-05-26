import { z } from "zod";

const DEV_KEY_PLACEHOLDER = "dev-master-key-32-bytes-minimum!";
const tlsModeSchema = z.enum(["true", "false", "auto"]).default("auto");

const workerConfigSchema = z
  .object({
    NODE_ENV: z
      .enum(["development", "production", "test"])
      .default("development"),
    DATABASE_URL: z
      .string()
      .default("postgresql://cursimob:cursimob@localhost:5432/cursimob"),
    DATABASE_SSL: tlsModeSchema,
    DATABASE_SSL_REJECT_UNAUTHORIZED: z
      .enum(["true", "false"])
      .default("true")
      .transform((v) => v === "true"),
    DATABASE_SSL_CA: z.string().optional(),
    REDIS_URL: z.string().default("redis://localhost:6379"),
    REDIS_TLS: tlsModeSchema,
    REDIS_TLS_REJECT_UNAUTHORIZED: z
      .enum(["true", "false"])
      .default("true")
      .transform((v) => v === "true"),
    REDIS_TLS_CA: z.string().optional(),
    KEY_ENCRYPTION_KEY: z
      .string()
      .min(32)
      .default(DEV_KEY_PLACEHOLDER),
    DATABASE_POOL_MAX: z.coerce.number().int().min(1).max(100).default(10),
    WORKER_CONCURRENCY: z.coerce.number().int().min(1).max(50).default(5),
    HEALTH_PORT: z.coerce.number().int().min(1).default(3001),
    RUN_EVENTS_RETENTION_DAYS: z.coerce.number().int().min(1).default(90),
  })
  .superRefine((data: { NODE_ENV: string; KEY_ENCRYPTION_KEY: string }, ctx) => {
    if (data.NODE_ENV !== "production") {
      return;
    }
    if (data.KEY_ENCRYPTION_KEY === DEV_KEY_PLACEHOLDER) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: "KEY_ENCRYPTION_KEY must be set in production",
        path: ["KEY_ENCRYPTION_KEY"],
      });
    }
  });

export type WorkerConfig = z.infer<typeof workerConfigSchema>;

let cached: WorkerConfig | undefined;

export function loadWorkerConfig(): WorkerConfig {
  if (!cached) {
    cached = workerConfigSchema.parse(process.env);
  }
  return cached;
}

/** Maps worker config env vars to shared TLS resolution input. */
export function toTlsEnv(config: WorkerConfig) {
  return {
    nodeEnv: config.NODE_ENV,
    databaseUrl: config.DATABASE_URL,
    databaseSsl: config.DATABASE_SSL,
    databaseSslRejectUnauthorized: config.DATABASE_SSL_REJECT_UNAUTHORIZED,
    databaseSslCa: config.DATABASE_SSL_CA,
    redisUrl: config.REDIS_URL,
    redisTls: config.REDIS_TLS,
    redisTlsRejectUnauthorized: config.REDIS_TLS_REJECT_UNAUTHORIZED,
    redisTlsCa: config.REDIS_TLS_CA,
  };
}

export { DEV_KEY_PLACEHOLDER };
