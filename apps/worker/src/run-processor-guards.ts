/** Whether a run has reached a terminal DB status and needs no further work. */
export function shouldSkipTerminalRun(status: string): boolean {
  return status === "done" || status === "error";
}

/** Whether an in-flight run should be resumed from Cursor instead of started fresh. */
export function shouldResumeExistingRun(run: {
  status: string;
  cursorRunId: string | null;
}): boolean {
  return run.cursorRunId != null && run.status === "running";
}

/** Prevents duplicate startRun when DB is running but cursorRunId is not persisted yet. */
export function shouldDeferStartWithoutCursorRunId(run: {
  status: string;
  cursorRunId: string | null;
}): boolean {
  return run.status === "running" && run.cursorRunId == null;
}
