import type { RunEvent } from "@cursimob/contracts";

export interface ChatHistoryToolCall {
  id: string;
  name: string;
  summary: string;
  status: string;
}

export interface ChatHistoryTurn {
  userPrompt: string;
  assistantText: string;
  toolCalls: ChatHistoryToolCall[];
  thinkingText: string;
  thinkingDurationMs: number | null;
}

interface RunContentState {
  assistantText: string;
  toolCalls: ChatHistoryToolCall[];
  thinkingText: string;
  thinkingDurationMs: number | null;
  thinkingCompleted: boolean;
}

const emptyContent = (): RunContentState => ({
  assistantText: "",
  toolCalls: [],
  thinkingText: "",
  thinkingDurationMs: null,
  thinkingCompleted: false,
});

/** Replays run events into chat turn content (mirrors mobile ChatRunContent). */
export function applyRunEventToContent(
  state: RunContentState,
  event: RunEvent,
): RunContentState {
  switch (event.type) {
    case "message":
      return {
        ...state,
        assistantText: state.assistantText + event.deltaText,
      };
    case "thinking": {
      if (event.completed) {
        return {
          ...state,
          thinkingCompleted: true,
          thinkingDurationMs: event.durationMs ?? state.thinkingDurationMs,
        };
      }
      if (!event.deltaText) {
        return state;
      }
      return {
        ...state,
        thinkingText: state.thinkingText + event.deltaText,
      };
    }
    case "tool_call": {
      const id = event.callId ?? `${event.name}-${state.toolCalls.length}`;
      const item: ChatHistoryToolCall = {
        id,
        name: event.name,
        summary: event.summary,
        status: event.status ?? "running",
      };
      const next = [...state.toolCalls];
      const index = next.findIndex((entry) => entry.id === id);
      if (index >= 0) {
        next[index] = item;
      } else {
        next.push(item);
      }
      return { ...state, toolCalls: next };
    }
    default:
      return state;
  }
}

/** Builds a chat turn from a prompt and replayed event stream. */
export function buildChatHistoryTurn(
  prompt: string,
  events: RunEvent[],
): ChatHistoryTurn | null {
  const trimmed = prompt.trim();
  if (!trimmed) {
    return null;
  }

  let content = emptyContent();
  for (const event of events) {
    content = applyRunEventToContent(content, event);
  }

  return {
    userPrompt: trimmed,
    assistantText: content.assistantText,
    toolCalls: content.toolCalls,
    thinkingText: content.thinkingText,
    thinkingDurationMs: content.thinkingDurationMs,
  };
}
