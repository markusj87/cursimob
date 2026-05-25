import { z } from "zod";

/** WebSocket and REST run event discriminated union. */
export const statusEventSchema = z.object({
  type: z.literal("status"),
  state: z.enum(["queued", "running", "done", "error"]),
  mode: z.enum(["agent", "plan"]).optional(),
});

export const messageEventSchema = z.object({
  type: z.literal("message"),
  role: z.literal("assistant"),
  deltaText: z.string(),
});

export const toolCallEventSchema = z.object({
  type: z.literal("tool_call"),
  name: z.string(),
  summary: z.string(),
  status: z.string().optional(),
});

export const fileDiffEventSchema = z.object({
  type: z.literal("file_diff"),
  path: z.string(),
  patch: z.string(),
});

export const planEventSchema = z.object({
  type: z.literal("plan"),
  markdown: z.string(),
});

export const pullRequestEventSchema = z.object({
  type: z.literal("pull_request"),
  number: z.number().int(),
  url: z.string(),
  branch: z.string(),
});

export const usageEventSchema = z.object({
  type: z.literal("usage"),
  tokensIn: z.number().int().optional(),
  tokensOut: z.number().int().optional(),
  cacheReadTokens: z.number().int().optional(),
  cacheWriteTokens: z.number().int().optional(),
});

export const errorEventSchema = z.object({
  type: z.literal("error"),
  code: z.string(),
  message: z.string(),
  retryable: z.boolean(),
  provider: z.string().optional(),
  helpUrl: z.string().optional(),
});

export const runEventSchema = z.discriminatedUnion("type", [
  statusEventSchema,
  messageEventSchema,
  toolCallEventSchema,
  fileDiffEventSchema,
  planEventSchema,
  pullRequestEventSchema,
  usageEventSchema,
  errorEventSchema,
]);

export type RunEvent = z.infer<typeof runEventSchema>;

export const runEventEnvelopeSchema = z.object({
  seq: z.number().int(),
  event: runEventSchema,
});

export type RunEventEnvelope = z.infer<typeof runEventEnvelopeSchema>;

export const apiErrorSchema = z.object({
  code: z.string(),
  message: z.string(),
  retryable: z.boolean(),
  details: z.record(z.unknown()).optional(),
});

export type ApiErrorBody = z.infer<typeof apiErrorSchema>;
