import type { RunEvent } from "@cursimob/contracts";
import { normalizeUsageRecord } from "./usage.js";

/** Maps SDK status strings to client wire states. */
export function mapSdkStatus(
  status: string,
): "queued" | "running" | "done" | "error" {
  switch (status.toUpperCase()) {
    case "CREATING":
      return "queued";
    case "RUNNING":
      return "running";
    case "FINISHED":
    case "CANCELLED":
      return "done";
    default:
      return "error";
  }
}

/** Best-effort parse of edit tool calls into file diff events. */
export function tryParseFileDiff(
  name: string,
  args: unknown,
  result: unknown,
): RunEvent | null {
  const editTools = new Set(["edit", "write", "applyPatch", "search_replace"]);
  if (!editTools.has(name)) {
    return null;
  }
  const a = args as Record<string, unknown> | undefined;
  const path =
    (a?.["path"] as string | undefined) ??
    (a?.["file_path"] as string | undefined) ??
    (a?.["target_file"] as string | undefined);
  if (!path) {
    return null;
  }
  const patch =
    (a?.["patch"] as string | undefined) ??
    (a?.["content"] as string | undefined) ??
    (typeof result === "string" ? result : JSON.stringify(result ?? {}));
  return { type: "file_diff", path, patch };
}

/** Extracts PR number from a GitHub PR URL. */
export function prNumberFromUrl(url: string): number {
  const match = /\/pull\/(\d+)/.exec(url);
  return match ? Number(match[1]) : 0;
}

export interface PersistContext {
  mode: string;
  planBuffer: string;
  assistantBuffer: string;
}

const TOOL_LABELS: Record<string, string> = {
  read_file: "Read",
  Read: "Read",
  grep_search: "Grep",
  Grep: "Grep",
  codebase_search: "Search",
  CodebaseSearch: "Search",
  list_dir: "List",
  ListDir: "List",
  run_terminal_cmd: "Terminal",
  Shell: "Terminal",
  web_search: "Web",
  WebSearch: "Web",
};

function humanizeToolName(name: string): string {
  return TOOL_LABELS[name] ?? name.replace(/_/g, " ");
}

function formatToolDetail(name: string, args: unknown): string {
  if (!args || typeof args !== "object") {
    return "";
  }
  const a = args as Record<string, unknown>;
  const path =
    a["path"] ??
    a["file_path"] ??
    a["target_file"] ??
    a["relative_workspace_path"];
  if (typeof path === "string" && path.trim()) {
    return path.trim();
  }
  const query = a["query"] ?? a["pattern"] ?? a["search_term"] ?? a["glob_pattern"];
  if (typeof query === "string" && query.trim()) {
    return query.trim();
  }
  const command = a["command"];
  if (typeof command === "string" && command.trim()) {
    return command.trim();
  }
  const target = a["target_directory"] ?? a["directory"];
  if (typeof target === "string" && target.trim()) {
    return target.trim();
  }
  return humanizeToolName(name);
}

function extractToolPayload(toolCall: unknown): { name: string; args?: unknown } {
  if (!toolCall || typeof toolCall !== "object") {
    return { name: "tool" };
  }
  const record = toolCall as Record<string, unknown>;
  const name =
    (typeof record["name"] === "string" && record["name"]) ||
    (typeof record["type"] === "string" && record["type"]) ||
    "tool";
  return {
    name,
    args: "args" in record ? record["args"] : undefined,
  };
}

function mapToolCallEvent(input: {
  callId?: string;
  name: string;
  status: "running" | "completed" | "error";
  args?: unknown;
  result?: unknown;
}): RunEvent[] {
  const summary = formatToolDetail(input.name, input.args) || humanizeToolName(input.name);
  const events: RunEvent[] = [
    {
      type: "tool_call",
      callId: input.callId,
      name: input.name,
      summary,
      status: input.status,
    },
  ];
  if (input.status === "completed") {
    const diff = tryParseFileDiff(input.name, input.args, input.result);
    if (diff) {
      events.push(diff);
    }
  }
  return events;
}

/** Normalizes SDK stream messages into client RunEvent envelopes. */
export function mapSdkMessage(
  msg: Record<string, unknown>,
  ctx: PersistContext,
): RunEvent[] {
  const type = String(msg["type"] ?? "");
  if (type !== "status") {
    return [];
  }
  const sdkStatus = String(msg["status"] ?? "RUNNING");
  return [
    {
      type: "status",
      state: mapSdkStatus(sdkStatus),
      mode: ctx.mode as "agent" | "plan",
    },
  ];
}

/** Maps onDelta InteractionUpdate to RunEvent envelopes. */
export function mapInteractionUpdate(
  update: Record<string, unknown>,
  ctx: PersistContext,
): RunEvent[] {
  const type = String(update["type"] ?? "");

  if (type === "text-delta") {
    const text = String(update["text"] ?? "");
    if (!text) {
      return [];
    }
    ctx.assistantBuffer += text;
    if (ctx.mode === "plan") {
      ctx.planBuffer += text;
    }
    return [{ type: "message", role: "assistant", deltaText: text }];
  }

  if (type === "thinking-delta") {
    const text = String(update["text"] ?? "");
    if (!text) {
      return [];
    }
    return [{ type: "thinking", deltaText: text }];
  }

  if (type === "thinking-completed") {
    return [
      {
        type: "thinking",
        completed: true,
        durationMs:
          typeof update["thinkingDurationMs"] === "number"
            ? update["thinkingDurationMs"]
            : undefined,
      },
    ];
  }

  if (
    type === "tool-call-started" ||
    type === "partial-tool-call" ||
    type === "tool-call-completed"
  ) {
    const callId =
      typeof update["callId"] === "string" ? update["callId"] : undefined;
    const payload = extractToolPayload(update["toolCall"]);
    const status =
      type === "tool-call-completed"
        ? "completed"
        : type === "tool-call-started"
          ? "running"
          : "running";
    const result =
      update["toolCall"] &&
      typeof update["toolCall"] === "object" &&
      "result" in (update["toolCall"] as Record<string, unknown>)
        ? (update["toolCall"] as Record<string, unknown>)["result"]
        : undefined;
    return mapToolCallEvent({
      callId,
      name: payload.name,
      status,
      args: payload.args,
      result,
    });
  }

  if (type === "turn-ended") {
    const usage = normalizeUsageRecord(update["usage"]);
    if (!usage) {
      return [];
    }
    return [
      {
        type: "usage",
        tokensIn: usage.inputTokens,
        tokensOut: usage.outputTokens,
        cacheReadTokens: usage.cacheReadTokens,
        cacheWriteTokens: usage.cacheWriteTokens,
      },
    ];
  }

  return [];
}

/** Builds terminal envelopes after run.wait(). */
export function buildTerminalEvents(input: {
  mode: string;
  planBuffer: string;
  git?: { branches?: Array<{ branch?: string; prUrl?: string }> };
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
