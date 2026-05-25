import { describe, expect, it } from "vitest";
import { redactForLog } from "./index.js";

describe("redactForLog", () => {
  it("strips known secret fields", () => {
    const input = {
      email: "user@example.com",
      apiKey: "sk-secret-key-12345",
      password: "hunter2",
      nested: { authorization: "Bearer eyJhbG" },
    };
    const out = redactForLog(input) as Record<string, unknown>;
    expect(out["apiKey"]).toBe("[REDACTED]");
    expect(out["password"]).toBe("[REDACTED]");
    expect((out["nested"] as Record<string, unknown>)["authorization"]).toBe(
      "[REDACTED]",
    );
    expect(out["email"]).toBe("user@example.com");
  });

  it("redacts bearer tokens in strings", () => {
    const out = redactForLog("token Bearer abc123xyz") as string;
    expect(out).not.toContain("abc123xyz");
    expect(out).toContain("[REDACTED]");
  });
});
