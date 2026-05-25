import { describe, expect, it } from "vitest";
import { buildApp } from "../app.js";

const integrationEnabled = process.env["INTEGRATION_TEST"] === "1";

describe.skipIf(!integrationEnabled)("database integration", () => {
  it("registers a user and returns tokens", async () => {
    const app = await buildApp();
    const email = `test-${Date.now()}@example.com`;
    const response = await app.inject({
      method: "POST",
      url: "/v1/auth/register",
      payload: {
        email,
        password: "secure-password-123",
        locale: "en",
      },
    });
    expect(response.statusCode).toBe(201);
    const body = response.json() as {
      accessToken: string;
      refreshToken: string;
    };
    expect(body.accessToken).toBeTruthy();
    expect(body.refreshToken).toBeTruthy();
    await app.close();
  });

  it("returns ready when postgres and redis are reachable", async () => {
    const app = await buildApp();
    const response = await app.inject({ method: "GET", url: "/readyz" });
    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: "ready" });
    await app.close();
  });
});
