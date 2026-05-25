const SDK_TERMINAL = new Set(["finished", "error", "cancelled"]);

/** Maps a Cursor SDK run status to a terminal DB status, or null if still active. */
export function mapSdkTerminalStatus(
  sdkStatus: string,
): "done" | "error" | "cancelled" | null {
  const normalized = sdkStatus.toLowerCase();
  if (!SDK_TERMINAL.has(normalized)) {
    return null;
  }
  if (normalized === "cancelled") {
    return "cancelled";
  }
  if (normalized === "error") {
    return "error";
  }
  return "done";
}

/** Whether a run DB status should skip worker processing. */
export function shouldSkipRunProcessing(status: string): boolean {
  return status === "done" || status === "error" || status === "cancelling";
}
