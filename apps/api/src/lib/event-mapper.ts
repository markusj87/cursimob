import type { RunEvent } from "@cursimob/contracts";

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
