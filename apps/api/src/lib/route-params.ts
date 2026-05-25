import { z } from "zod";

export const uuidParamSchema = z.object({
  id: z.string().uuid(),
});

export const afterSeqQuerySchema = z.object({
  afterSeq: z.coerce.number().int().min(0).max(1_000_000).optional(),
});
