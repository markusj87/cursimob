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
    const events = mapInteractionUpdate(
      { type: "text-delta", text: "hello" },
      ctx,
    );
    expect(events).toEqual([
      { type: "message", role: "assistant", deltaText: "hello" },
    ]);
  });

  it("builds terminal plan and PR events", () => {
    const events = buildTerminalEvents({
      mode: "plan",
      planBuffer: "# Plan",
      git: { branches: [{ branch: "feat/x", prUrl: "https://github.com/o/r/pull/1" }] },
      usage: { inputTokens: 10, outputTokens: 5 },
    });
    const types = events.map((e: RunEvent) => e.type);
    expect(types).toContain("plan");
    expect(types).toContain("pull_request");
    expect(types).toContain("usage");
  });
});
