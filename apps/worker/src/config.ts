import { z } from "zod";

const DEV_JWT_PLACEHOLDER = "dev-jwt-secret-change-me-in-production-32chars";
const DEV_KEY_PLACEHOLDER = "dev-master-key-32-bytes-minimum!";

const workerConfigSchema = z
  .object({
    NODE_ENV: z
      .enum(["development", "production", "test"])
      .default("development"),
    DATABASE_URL: z
      .string()
      .default("postgresql://cursimob:cursimob@localhost:5432/cursimob"),
    REDIS_URL: z.string().default("redis://localhost:6379"),
    KEY_ENCRYPTION_KEY: z
      .string()
      .min(32)
      .default(DEV_KEY_PLACEHOLDER),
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

export { DEV_KEY_PLACEHOLDER };
