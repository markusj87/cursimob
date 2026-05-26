/** Typed application error codes returned to clients. */
export type AppErrorCode =
  | "unauthorized"
  | "forbidden"
  | "not_found"
  | "agent_not_found"
  | "validation_error"
  | "conflict"
  | "agent_busy"
  | "integration_not_connected"
  | "rate_limited"
  | "internal_error";

/** Structured error safe to map to HTTP responses and localized UI. */
export interface AppError {
  readonly code: AppErrorCode;
  readonly message: string;
  readonly retryable: boolean;
  readonly details?: Record<string, unknown>;
}

/** Discriminated result for service-layer operations. */
export type Result<T, E extends AppError = AppError> =
  | { readonly ok: true; readonly value: T }
  | { readonly ok: false; readonly error: E };

export function ok<T>(value: T): Result<T, never> {
  return { ok: true, value };
}

export function err<E extends AppError>(error: E): Result<never, E> {
  return { ok: false, error };
}

const REDACT_PATHS = [
  "authorization",
  "Authorization",
  "x-api-key",
  "apiKey",
  "api_key",
  "password",
  "passwordHash",
  "ciphertext",
  "wrappedDataKey",
  "refreshToken",
  "accessToken",
  "cursorApiKey",
] as const;

const REDACT_PATTERN =
  /(Bearer\s+[^\s]+|sk-[a-zA-Z0-9]+|key_[a-zA-Z0-9]+)/gi;

/** Returns a copy with sensitive fields replaced. */
export function redactForLog(value: unknown): unknown {
  if (value === null || value === undefined) {
    return value;
  }
  if (typeof value === "string") {
    return value.replace(REDACT_PATTERN, "[REDACTED]");
  }
  if (Array.isArray(value)) {
    return value.map(redactForLog);
  }
  if (typeof value === "object") {
    const out: Record<string, unknown> = {};
    for (const [key, val] of Object.entries(value)) {
      if ((REDACT_PATHS as readonly string[]).includes(key)) {
        out[key] = "[REDACTED]";
      } else {
        out[key] = redactForLog(val);
      }
    }
    return out;
  }
  return value;
}

export * from "./event-mapper.js";
export * from "./crypto.js";
export * from "./queue.js";
export * from "./tls.js";
export * from "./composer-skills.js";
export * from "./usage.js";
