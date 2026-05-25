import { describe, expect, it } from "vitest";
import { buildApp } from "../app.js";

describe("auth routes", () => {
  it("rejects invalid login payload with 400", async () => {
    const app = await buildApp();
    const response = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: "not-an-email", password: "short" },
    });
    expect(response.statusCode).toBe(400);
    await app.close();
  });

  it("returns 401 for protected routes without a token", async () => {
    const app = await buildApp();
    const response = await app.inject({ method: "GET", url: "/v1/me" });
    expect(response.statusCode).toBe(401);
    await app.close();
  });
});
