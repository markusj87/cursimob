import { describe, expect, it } from "vitest";
import { buildApp } from "../app.js";

const integrationEnabled = process.env["INTEGRATION_TEST"] === "1";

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

  it.skipIf(!integrationEnabled)(
    "accepts forgot-password without revealing account existence",
    async () => {
      const app = await buildApp();
      const response = await app.inject({
        method: "POST",
        url: "/v1/auth/forgot-password",
        payload: { email: "missing@example.com" },
      });
      expect(response.statusCode).toBe(202);
      expect(response.json()).toEqual({ accepted: true });
      await app.close();
    },
  );
});
