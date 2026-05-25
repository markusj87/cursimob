import type { AppError } from "@cursimob/shared";

/** Maps Cursor SDK errors to typed API errors. */
export function mapCursorError(error: unknown): AppError {
  const err = error as {
    name?: string;
    message?: string;
    isRetryable?: boolean;
    code?: string;
    provider?: string;
    helpUrl?: string;
    status?: number;
  };

  if (err.name === "AuthenticationError") {
    return {
      code: "unauthorized",
      message: "Invalid Cursor API key",
      retryable: false,
    };
  }
  if (err.name === "AgentBusyError" || err.code === "agent_busy") {
    return {
      code: "agent_busy",
      message: "Agent already has an active run",
      retryable: false,
    };
  }
  if (err.name === "IntegrationNotConnectedError") {
    return {
      code: "integration_not_connected",
      message: "Git provider is not connected",
      retryable: false,
      details: { provider: err.provider, helpUrl: err.helpUrl },
    };
  }
  if (err.name === "RateLimitError") {
    return {
      code: "rate_limited",
      message: "Cursor rate limit exceeded",
      retryable: true,
    };
  }
  if (err.name === "NetworkError") {
    return {
      code: "internal_error",
      message: "Cursor service unavailable",
      retryable: true,
    };
  }
  if (err.name === "ConfigurationError") {
    return {
      code: "validation_error",
      message: err.message ?? "Invalid configuration",
      retryable: false,
    };
  }

  return {
    code: "internal_error",
    message: "Unexpected Cursor SDK error",
    retryable: Boolean(err.isRetryable),
  };
}
