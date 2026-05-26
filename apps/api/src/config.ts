import { z } from "zod";

const DEV_JWT_SECRET = "dev-jwt-secret-change-me-in-production-32chars";
const DEV_KEY_ENCRYPTION_KEY = "dev-master-key-32-bytes-minimum!";
const tlsModeSchema = z.enum(["true", "false", "auto"]).default("auto");

/** Validates environment once at startup; fails fast on missing vars. */
const configSchema = z
  .object({
    NODE_ENV: z
      .enum(["development", "production", "test"])
      .default("development"),
    PORT: z.coerce.number().default(3000),
    HOST: z.string().default("0.0.0.0"),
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
    JWT_SECRET: z.string().min(32).default(DEV_JWT_SECRET),
    JWT_ACCESS_TTL_SECONDS: z.coerce.number().default(600),
    JWT_REFRESH_TTL_DAYS: z.coerce.number().default(30),
    KEY_ENCRYPTION_KEY: z.string().min(32).default(DEV_KEY_ENCRYPTION_KEY),
    CORS_ORIGINS: z.string().default("http://localhost:*"),
    FEATURE_MULTI_REPO: z
      .enum(["true", "false"])
      .default("false")
      .transform((v) => v === "true"),
    RUN_EVENTS_RETENTION_DAYS: z.coerce.number().int().min(1).default(90),
    DATABASE_POOL_MAX: z.coerce.number().int().min(1).max(100).default(10),
    BODY_LIMIT_BYTES: z.coerce.number().int().min(1024).default(1_048_576),
    APP_PUBLIC_URL: z.string().url().default("http://localhost:3000"),
    PASSWORD_RESET_TTL_MINUTES: z.coerce.number().int().min(5).max(1440).default(60),
  })
  .superRefine((data, ctx) => {
    if (data.NODE_ENV !== "production") {
      return;
    }
    if (data.JWT_SECRET === DEV_JWT_SECRET) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: "JWT_SECRET must be set in production",
        path: ["JWT_SECRET"],
      });
    }
    if (data.KEY_ENCRYPTION_KEY === DEV_KEY_ENCRYPTION_KEY) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: "KEY_ENCRYPTION_KEY must be set in production",
        path: ["KEY_ENCRYPTION_KEY"],
      });
    }
    const origins = data.CORS_ORIGINS.split(",").map((o) => o.trim());
    for (const origin of origins) {
      if (origin.includes("*")) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: "CORS_ORIGINS must not contain wildcards in production",
          path: ["CORS_ORIGINS"],
        });
        break;
      }
    }
  });

export type AppConfig = z.infer<typeof configSchema>;

let cached: AppConfig | undefined;

export function loadConfig(): AppConfig {
  if (!cached) {
    cached = configSchema.parse(process.env);
  }
  return cached;
}

/** Maps API config env vars to shared TLS resolution input. */
export function toTlsEnv(config: AppConfig) {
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
