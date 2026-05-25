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

  it("ignores non-status SDK stream messages", () => {
    const ctx = { mode: "agent", planBuffer: "", assistantBuffer: "" };
    expect(
      mapSdkMessage(
        {
          type: "assistant",
          message: { content: [{ type: "text", text: "hello" }] },
        },
        ctx,
      ),
    ).toEqual([]);
    expect(ctx.assistantBuffer).toBe("");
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
    expect(ctx.assistantBuffer).toBe("hello");
  });

  it("maps thinking and tool call interaction updates", () => {
    const ctx = { mode: "agent", planBuffer: "", assistantBuffer: "" };
    expect(
      mapInteractionUpdate({ type: "thinking-delta", text: "Planning" }, ctx),
    ).toEqual([{ type: "thinking", deltaText: "Planning" }]);

    const started = mapInteractionUpdate(
      {
        type: "tool-call-started",
        callId: "call-1",
        toolCall: { name: "read_file", args: { path: "lib/main.dart" } },
      },
      ctx,
    );
    expect(started[0]).toEqual({
      type: "tool_call",
      callId: "call-1",
      name: "read_file",
      summary: "lib/main.dart",
      status: "running",
    });

    const completed = mapInteractionUpdate(
      {
        type: "tool-call-completed",
        callId: "call-1",
        toolCall: { name: "read_file", args: { path: "lib/main.dart" } },
      },
      ctx,
    );
    expect(completed[0]).toEqual({
      type: "tool_call",
      callId: "call-1",
      name: "read_file",
      summary: "lib/main.dart",
      status: "completed",
    });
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
