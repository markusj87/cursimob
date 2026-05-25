import type { AppError } from "@cursimob/shared";

/** Maps Cursor SDK errors to typed API errors. */
export function mapCursorError(error: unknown): AppError {
  const err = error as {
    name?: string;
    message?: string;
    isRetryable?: boolean;
    code?: string;
    protoErrorCode?: string;
    provider?: string;
    helpUrl?: string;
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
    if (isAgentMissingError(err)) {
      return {
        code: "agent_not_found",
        message:
          err.message?.replace(/^\[[^\]]+\]\s*/, "") ??
          "Cursor cloud agent not found",
        retryable: true,
      };
    }
    return {
      code: "validation_error",
      message: err.message ?? "Invalid configuration",
      retryable: false,
    };
  }
  if (err.name === "UnknownAgentError" && isAgentMissingError(err)) {
    return {
      code: "agent_not_found",
      message:
        err.message?.replace(/^\[[^\]]+\]\s*/, "") ??
        "Cursor cloud agent not found",
      retryable: true,
    };
  }

  if (isAgentMissingError(err)) {
    return {
      code: "agent_not_found",
      message:
        err.message?.replace(/^\[[^\]]+\]\s*/, "") ??
        "Cursor cloud agent not found",
      retryable: true,
    };
  }

  return {
    code: "internal_error",
    message: err.message ?? "Unexpected Cursor SDK error",
    retryable: Boolean(err.isRetryable),
  };
}

function isAgentMissingError(err: {
  code?: string;
  protoErrorCode?: string;
  message?: string;
}): boolean {
  const code = err.code ?? err.protoErrorCode;
  if (code === "agent_not_found" || code === "agent_archived") {
    return true;
  }
  const message = err.message?.toLowerCase() ?? "";
  return (
    message.includes("agent_not_found") || message.includes("agent not found")
  );
}

/** Whether a mapped API error indicates the Cursor cloud agent must be recreated. */
export function isAgentNotFoundError(error: AppError): boolean {
  return (
    error.code === "agent_not_found" ||
    error.message.toLowerCase().includes("agent not found")
  );
}
