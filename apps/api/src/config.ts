import { z } from "zod";

const DEV_JWT_SECRET = "dev-jwt-secret-change-me-in-production-32chars";
const DEV_KEY_ENCRYPTION_KEY = "dev-master-key-32-bytes-minimum!";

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
    REDIS_URL: z.string().default("redis://localhost:6379"),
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
    BODY_LIMIT_BYTES: z.coerce.number().int().min(1024).default(1_048_576),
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
  });

export type AppConfig = z.infer<typeof configSchema>;

let cached: AppConfig | undefined;

export function loadConfig(): AppConfig {
  if (!cached) {
    cached = configSchema.parse(process.env);
  }
  return cached;
}
