import { z } from "zod";

export const registerSchema = z
  .object({
    email: z.string().email(),
    password: z.string().min(8),
    locale: z.enum(["en", "sv"]).optional(),
  })
  .strict();

export const loginSchema = z
  .object({
    email: z.string().email(),
    password: z.string().min(1),
  })
  .strict();

export const refreshSchema = z
  .object({
    refreshToken: z.string().min(1),
  })
  .strict();

export const putKeySchema = z
  .object({
    cursorApiKey: z.string().min(1),
  })
  .strict();

export const patchMeSchema = z
  .object({
    locale: z.enum(["en", "sv"]).optional(),
    theme: z.enum(["dark", "light"]).optional(),
    onboardingStep: z.number().int().min(0).max(4).optional(),
  })
  .strict();

export const createAgentSchema = z
  .object({
    title: z.string().min(1).max(100).optional(),
    repoUrl: z.string().url(),
    baseBranch: z.string().min(1).default("main"),
    defaultModel: z.string().optional(),
    defaultParams: z
      .array(z.object({ id: z.string(), value: z.string() }).strict())
      .optional(),
    defaultMode: z.enum(["agent", "plan"]).optional(),
  })
  .strict();

export const startRunSchema = z
  .object({
    prompt: z.string().min(1),
    model: z.string().optional(),
    params: z
      .array(z.object({ id: z.string(), value: z.string() }).strict())
      .optional(),
    mode: z.enum(["agent", "plan"]).optional(),
  })
  .strict();

export const patchAgentSchema = z
  .object({
    title: z.string().min(1).max(100).optional(),
    defaultModel: z.string().optional(),
    defaultParams: z
      .array(z.object({ id: z.string(), value: z.string() }).strict())
      .optional(),
    defaultMode: z.enum(["agent", "plan"]).optional(),
  })
  .strict();

export const budgetSchema = z
  .object({
    tokenCeiling: z.number().int().min(1),
    period: z.enum(["daily", "agent"]),
    warnAtPct: z.number().int().min(1).max(100).optional(),
  })
  .strict();
