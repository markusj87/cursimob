import { describe, expect, it } from "vitest";
import { mapCursorError } from "./errors.js";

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

  it("maps IntegrationNotConnectedError with helpUrl", () => {
    const out = mapCursorError({
      name: "IntegrationNotConnectedError",
      provider: "github",
      helpUrl: "https://cursor.com/settings",
    });
    expect(out.code).toBe("integration_not_connected");
    expect(out.details).toEqual({
      provider: "github",
      helpUrl: "https://cursor.com/settings",
    });
  });

  it("maps AuthenticationError", () => {
    const out = mapCursorError({ name: "AuthenticationError" });
    expect(out.code).toBe("unauthorized");
  });

  it("maps agent_not_found from SDK codes", () => {
    const out = mapCursorError({
      name: "ConfigurationError",
      code: "agent_not_found",
      message: "[agent_not_found] Agent not found",
    });
    expect(out.code).toBe("agent_not_found");
    expect(out.message).toBe("Agent not found");
    expect(out.retryable).toBe(true);
  });
});
