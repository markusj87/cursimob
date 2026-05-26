import { describe, expect, it } from "vitest";
import { normalizeUsageRecord, usageTokensFromRunEvent } from "./usage.js";

describe("normalizeUsageRecord", () => {
  it("reads canonical input/output token fields", () => {
    expect(
      normalizeUsageRecord({ inputTokens: 12, outputTokens: 7 }),
    ).toEqual({ inputTokens: 12, outputTokens: 7 });
  });

  it("reads alternate Cursor SDK field names", () => {
    expect(
      normalizeUsageRecord({ promptTokens: 100, completionTokens: 42 }),
    ).toEqual({ inputTokens: 100, outputTokens: 42 });
  });

  it("returns null for empty usage payloads", () => {
    expect(normalizeUsageRecord(null)).toBeNull();
    expect(normalizeUsageRecord({})).toBeNull();
  });
});

describe("usageTokensFromRunEvent", () => {
  it("maps usage events to normalized counts", () => {
    expect(
      usageTokensFromRunEvent({
        type: "usage",
        tokensIn: 5,
        tokensOut: 3,
      }),
    ).toEqual({ inputTokens: 5, outputTokens: 3 });
  });
});
