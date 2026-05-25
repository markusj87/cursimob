import type { RunEvent } from "@cursimob/contracts";
import {
  mapSdkStatus,
  prNumberFromUrl,
  tryParseFileDiff,
} from "./event-mapper.js";

interface PersistContext {
  mode: string;
  planBuffer: string;
  assistantBuffer: string;
}

/** Normalizes SDK stream messages into client RunEvent envelopes. */
export function mapSdkMessage(
  msg: Record<string, unknown>,
  ctx: PersistContext,
): RunEvent[] {
  const type = String(msg["type"] ?? "");
  switch (type) {
    case "status": {
      const sdkStatus = String(msg["status"] ?? "RUNNING");
      return [
        {
          type: "status",
          state: mapSdkStatus(sdkStatus),
          mode: ctx.mode as "agent" | "plan",
        },
      ];
    }
    case "assistant": {
      const message = msg["message"] as
        | { content?: Array<{ type?: string; text?: string }> }
        | undefined;
      const events: RunEvent[] = [];
      for (const block of message?.content ?? []) {
        if (block.type === "text" && block.text) {
          ctx.assistantBuffer += block.text;
          if (ctx.mode === "plan") {
            ctx.planBuffer += block.text;
          }
          events.push({
            type: "message",
            role: "assistant",
            deltaText: block.text,
          });
        }
      }
      return events;
    }
    case "tool_call": {
      const name = String(msg["name"] ?? "tool");
      const status = String(msg["status"] ?? "running");
      const events: RunEvent[] = [
        {
          type: "tool_call",
          name,
          summary: `${name} ${status}`,
          status,
        },
      ];
      const diff = tryParseFileDiff(name, msg["args"], msg["result"]);
      if (diff) {
        events.push(diff);
      }
      return events;
    }
    case "thinking":
      return [];
    default:
      return [];
  }
}

/** Maps onDelta InteractionUpdate to RunEvent envelopes. */
export function mapInteractionUpdate(
  update: Record<string, unknown>,
  ctx: PersistContext,
): RunEvent[] {
  const type = String(update["type"] ?? "");
  if (type === "text-delta") {
    const text = String(update["text"] ?? "");
    ctx.assistantBuffer += text;
    if (ctx.mode === "plan") {
      ctx.planBuffer += text;
    }
    return [{ type: "message", role: "assistant", deltaText: text }];
  }
  if (type === "turn-ended") {
    const usage = update["usage"] as Record<string, number> | undefined;
    if (!usage) {
      return [];
    }
    return [
      {
        type: "usage",
        tokensIn: usage["inputTokens"],
        tokensOut: usage["outputTokens"],
        cacheReadTokens: usage["cacheReadTokens"],
        cacheWriteTokens: usage["cacheWriteTokens"],
      },
    ];
  }
  return [];
}

/** Builds terminal envelopes after run.wait(). */
export function buildTerminalEvents(input: {
  mode: string;
  planBuffer: string;
  git?: {
    branches?: Array<{ branch?: string; prUrl?: string }>;
  };
  usage?: Record<string, number>;
}): RunEvent[] {
  const events: RunEvent[] = [];
  if (input.mode === "plan" && input.planBuffer) {
    events.push({ type: "plan", markdown: input.planBuffer });
  }
  if (input.usage) {
    events.push({
      type: "usage",
      tokensIn: input.usage["inputTokens"],
      tokensOut: input.usage["outputTokens"],
      cacheReadTokens: input.usage["cacheReadTokens"],
      cacheWriteTokens: input.usage["cacheWriteTokens"],
    });
  }
  for (const branch of input.git?.branches ?? []) {
    if (branch.prUrl) {
      events.push({
        type: "pull_request",
        number: prNumberFromUrl(branch.prUrl),
        url: branch.prUrl,
        branch: branch.branch ?? "",
      });
    }
  }
  return events;
}
