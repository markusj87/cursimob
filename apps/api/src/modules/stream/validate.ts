import { afterSeqQuerySchema, uuidParamSchema } from "../../lib/route-params.js";

export type StreamGateError = "validation_error" | "unauthorized" | "forbidden";

export interface ParsedStreamRequest {
  runId: string;
  afterSeq: number;
}

/** Validates WebSocket stream path/query parameters. */
export function parseStreamRequest(
  params: unknown,
  query: unknown,
): ParsedStreamRequest | StreamGateError {
  const parsedParams = uuidParamSchema.safeParse(params);
  if (!parsedParams.success) {
    return "validation_error";
  }
  const parsedQuery = afterSeqQuerySchema.safeParse(query);
  if (!parsedQuery.success) {
    return "validation_error";
  }
  return {
    runId: parsedParams.data.id,
    afterSeq: parsedQuery.data.afterSeq ?? 0,
  };
}

/** Ensures the authenticated user owns the requested run. */
export function authorizeStreamRun(
  decodedUserId: string | undefined,
  run: { userId: string } | null | undefined,
): StreamGateError | null {
  if (!decodedUserId) {
    return "unauthorized";
  }
  if (!run || run.userId !== decodedUserId) {
    return "forbidden";
  }
  return null;
}

/** Filters replay events to those after the client sequence cursor. */
export function filterReplayEvents<T extends { seq: number }>(
  events: T[],
  afterSeq: number,
): T[] {
  return events.filter((event) => event.seq > afterSeq);
}
