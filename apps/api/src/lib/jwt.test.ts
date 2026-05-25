import { describe, expect, it } from "vitest";
import jwt from "jsonwebtoken";
import { extractBearerToken, verifyAccessToken } from "./jwt.js";

describe("verifyAccessToken", () => {
  const secret = "test-secret-key-with-enough-length-32";

  it("verifies HS256 tokens", () => {
    const token = jwt.sign(
      { sub: "user-1", email: "a@b.com" },
      secret,
      { algorithm: "HS256", expiresIn: 60 },
    );
    const payload = verifyAccessToken(token, secret);
    expect(payload.sub).toBe("user-1");
  });
});

describe("extractBearerToken", () => {
  it("reads Authorization header", () => {
    expect(extractBearerToken("Bearer abc123", undefined)).toBe("abc123");
  });

  it("reads Sec-WebSocket-Protocol bearer prefix", () => {
    expect(extractBearerToken(undefined, "bearer.token123, json")).toBe(
      "token123",
    );
  });

  it("returns null when missing", () => {
    expect(extractBearerToken(undefined, undefined)).toBeNull();
  });
});
