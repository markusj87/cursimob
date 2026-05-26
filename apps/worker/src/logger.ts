import { redactForLog } from "@cursimob/shared";

type LogLevel = "info" | "warn" | "error";

/** Structured JSON logs for worker processes. */
export function log(
  level: LogLevel,
  message: string,
  fields?: Record<string, unknown>,
): void {
  const line = JSON.stringify({
    level,
    msg: message,
    service: "cursimob-worker",
    ts: new Date().toISOString(),
    ...(fields ? (redactForLog(fields) as Record<string, unknown>) : {}),
  });
  if (level === "error") {
    console.error(line);
    return;
  }
  console.log(line);
}
