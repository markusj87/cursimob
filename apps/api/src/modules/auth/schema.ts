import { runInputSchema, runModeSchema } from "@cursimob/contracts";
import { z } from "zod";

export const MAX_PASSWORD_LENGTH = 128;
export const MAX_PROMPT_LENGTH = 32_000;
export const MAX_API_KEY_LENGTH = 512;
export const MAX_IDEMPOTENCY_KEY_LENGTH = 128;
export const MAX_EMAIL_LENGTH = 254;

export const registerSchema = z
  .object({
    email: z.string().email().max(MAX_EMAIL_LENGTH),
    password: z.string().min(8).max(MAX_PASSWORD_LENGTH),
    locale: z.enum(["en", "sv", "es", "fr", "de"]).optional(),
  })
  .strict();

export const loginSchema = z
  .object({
    email: z.string().email().max(MAX_EMAIL_LENGTH),
    password: z.string().min(1).max(MAX_PASSWORD_LENGTH),
  })
  .strict();

export const refreshSchema = z
  .object({
    refreshToken: z.string().min(1).max(512),
  })
  .strict();

export const forgotPasswordSchema = z
  .object({
    email: z.string().email().max(MAX_EMAIL_LENGTH),
  })
  .strict();

export const resetPasswordSchema = z
  .object({
    token: z.string().min(1).max(512),
    password: z.string().min(8).max(MAX_PASSWORD_LENGTH),
  })
  .strict();

export const putKeySchema = z
  .object({
    cursorApiKey: z.string().min(1).max(MAX_API_KEY_LENGTH),
  })
  .strict();

export const patchMeSchema = z
  .object({
    locale: z.enum(["en", "sv", "es", "fr", "de"]).optional(),
    theme: z.enum(["dark", "light"]).optional(),
    onboardingStep: z.number().int().min(0).max(4).optional(),
  })
  .strict();

export const deleteAccountSchema = z
  .object({
    password: z.string().min(1).max(MAX_PASSWORD_LENGTH),
  })
  .strict();

export const createAgentSchema = z
  .object({
    title: z.string().min(1).max(100).optional(),
    repoUrl: z.string().url().max(2048),
    baseBranch: z.string().min(1).max(256).default("main"),
    defaultModel: z.string().max(128).optional(),
    defaultParams: z
      .array(
        z
          .object({ id: z.string().max(128), value: z.string().max(512) })
          .strict(),
      )
      .max(20)
      .optional(),
    defaultMode: runModeSchema.optional(),
  })
  .strict();

export const startRunSchema = z
  .object({
    prompt: z.string().min(1).max(MAX_PROMPT_LENGTH),
    model: z.string().max(128).optional(),
    params: z
      .array(
        z
          .object({ id: z.string().max(128), value: z.string().max(512) })
          .strict(),
      )
      .max(20)
      .optional(),
    mode: runModeSchema.optional(),
    runInput: runInputSchema.optional(),
  })
  .strict();

export const patchAgentSchema = z
  .object({
    title: z.string().min(1).max(100).optional(),
    defaultModel: z.string().max(128).optional(),
    defaultParams: z
      .array(
        z
          .object({ id: z.string().max(128), value: z.string().max(512) })
          .strict(),
      )
      .max(20)
      .optional(),
    defaultMode: runModeSchema.optional(),
  })
  .strict();

export const budgetSchema = z
  .object({
    tokenCeiling: z.number().int().min(1),
    period: z.enum(["daily", "agent"]),
    warnAtPct: z.number().int().min(1).max(100).optional(),
  })
  .strict();
