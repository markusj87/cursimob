import type { RunEvent } from "@cursimob/contracts";

export interface NormalizedUsage {
  inputTokens: number;
  outputTokens: number;
  cacheReadTokens?: number;
  cacheWriteTokens?: number;
}

function toNonNegativeInt(value: unknown): number {
  const n = Number(value);
  return Number.isFinite(n) && n > 0 ? Math.floor(n) : 0;
}

function toOptionalInt(value: unknown): number | undefined {
  const n = Number(value);
  return Number.isFinite(n) && n >= 0 ? Math.floor(n) : undefined;
}

/** Normalizes Cursor/SDK usage payloads to input/output token counts. */
export function normalizeUsageRecord(
  usage: unknown,
): NormalizedUsage | null {
  if (!usage || typeof usage !== "object") {
    return null;
  }
  const record = usage as Record<string, unknown>;
  const inputTokens = toNonNegativeInt(
    record["inputTokens"] ??
      record["tokensIn"] ??
      record["promptTokens"] ??
      record["input_tokens"] ??
      record["prompt_tokens"],
  );
  const outputTokens = toNonNegativeInt(
    record["outputTokens"] ??
      record["tokensOut"] ??
      record["completionTokens"] ??
      record["output_tokens"] ??
      record["completion_tokens"],
  );
  const cacheReadTokens = toOptionalInt(
    record["cacheReadTokens"] ?? record["cache_read_tokens"],
  );
  const cacheWriteTokens = toOptionalInt(
    record["cacheWriteTokens"] ?? record["cache_write_tokens"],
  );

  if (
    inputTokens === 0 &&
    outputTokens === 0 &&
    cacheReadTokens == null &&
    cacheWriteTokens == null
  ) {
    return null;
  }

  return {
    inputTokens,
    outputTokens,
    cacheReadTokens,
    cacheWriteTokens,
  };
}

/** Extracts token counts from a persisted usage RunEvent. */
export function usageTokensFromRunEvent(
  event: RunEvent,
): NormalizedUsage | null {
  if (event.type !== "usage") {
    return null;
  }
  return normalizeUsageRecord({
    inputTokens: event.tokensIn,
    outputTokens: event.tokensOut,
    cacheReadTokens: event.cacheReadTokens,
    cacheWriteTokens: event.cacheWriteTokens,
  });
}
