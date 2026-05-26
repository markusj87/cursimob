/** Modes the Cursor cloud SDK accepts on agent.send() (see cursor.com/docs/sdk/typescript). */
export const CURSOR_SDK_RUN_MODES = ["agent", "plan"] as const;

export type CursorSdkRunMode = (typeof CURSOR_SDK_RUN_MODES)[number];

/** Returns true when mode can be forwarded to @cursor/sdk for cloud runs. */
export function isCursorSdkRunMode(mode: string): mode is CursorSdkRunMode {
  return (CURSOR_SDK_RUN_MODES as readonly string[]).includes(mode);
}

/** User-facing modes stored in Postgres that cloud agents cannot execute yet. */
export function isUnsupportedCloudRunMode(mode: string | undefined): boolean {
  return mode != null && !isCursorSdkRunMode(mode);
}
