import { describe, expect, it } from "vitest";
import { buildChatHistoryTurn } from "./chat-history.js";

describe("buildChatHistoryTurn", () => {
  it("replays assistant and thinking events into a turn", () => {
    const turn = buildChatHistoryTurn("Fix the bug", [
      { type: "thinking", deltaText: "Analyzing" },
      { type: "thinking", completed: true, durationMs: 1200 },
      { type: "message", role: "assistant", deltaText: "Done." },
    ]);

    expect(turn).toEqual({
      userPrompt: "Fix the bug",
      assistantText: "Done.",
      toolCalls: [],
      thinkingText: "Analyzing",
      thinkingDurationMs: 1200,
    });
  });

  it("returns null for empty prompts", () => {
    expect(buildChatHistoryTurn("   ", [])).toBeNull();
  });
});
