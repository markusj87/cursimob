import { describe, expect, it } from "vitest";
import {
  buildTerminalEvents,
  mapInteractionUpdate,
  mapSdkMessage,
} from "./event-mapper.js";
import type { RunEvent } from "@cursimob/contracts";

describe("event envelope mapping", () => {
  it("maps SDK status to wire state", () => {
    const ctx = { mode: "agent", planBuffer: "", assistantBuffer: "" };
    const events = mapSdkMessage({ type: "status", status: "CREATING" }, ctx);
    expect(events[0]).toEqual({
      type: "status",
      state: "queued",
      mode: "agent",
    });
  });

  it("synthesizes message deltas from onDelta", () => {
    const ctx = { mode: "agent", planBuffer: "", assistantBuffer: "" };
    const events = mapInteractionUpdate({ type: "text-delta", text: "Hi" }, ctx);
    expect(events[0]).toEqual({
      type: "message",
      role: "assistant",
      deltaText: "Hi",
    });
  });

  it("builds terminal pull_request and usage envelopes", () => {
    const events = buildTerminalEvents({
      mode: "plan",
      planBuffer: "# Plan",
      git: {
        branches: [
          {
            prUrl: "https://github.com/org/repo/pull/42",
            branch: "cursor/feature",
          },
        ],
      },
      usage: { inputTokens: 10, outputTokens: 5 },
    });
    expect(events.some((e: RunEvent) => e.type === "plan")).toBe(true);
    expect(events.some((e: RunEvent) => e.type === "pull_request")).toBe(true);
    expect(events.some((e: RunEvent) => e.type === "usage")).toBe(true);
  });
});
