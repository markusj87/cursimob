import { describe, expect, it } from "vitest";
import { isAgentNotFoundError, mapCursorError } from "./errors.js";

describe("mapCursorError", () => {
  it("maps AgentBusyError", () => {
    const out = mapCursorError({
      name: "AgentBusyError",
      code: "agent_busy",
      isRetryable: false,
    });
    expect(out.code).toBe("agent_busy");
    expect(out.retryable).toBe(false);
  });

  it("maps RateLimitError as retryable", () => {
    const out = mapCursorError({ name: "RateLimitError" });
    expect(out.code).toBe("rate_limited");
    expect(out.retryable).toBe(true);
  });

  it("maps agent_not_found from SDK codes", () => {
    const out = mapCursorError({
      name: "ConfigurationError",
      code: "agent_not_found",
      message: "[agent_not_found] Agent not found",
    });
    expect(out.code).toBe("agent_not_found");
    expect(out.message).toBe("Agent not found");
  });
});

describe("isAgentNotFoundError", () => {
  it("detects agent_not_found code", () => {
    expect(
      isAgentNotFoundError({
        code: "agent_not_found",
        message: "missing",
        retryable: true,
      }),
    ).toBe(true);
  });
});
