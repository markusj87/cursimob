import { describe, expect, it } from "vitest";
import { buildApp } from "../app.js";

describe("protected chat and usage routes", () => {
  it("returns 401 for POST /v1/agents/:id/runs without a token", async () => {
    const app = await buildApp();
    const response = await app.inject({
      method: "POST",
      url: "/v1/agents/00000000-0000-7000-8000-000000000001/runs",
      payload: { prompt: "hello" },
      headers: { "idempotency-key": "test-key" },
    });
    expect(response.statusCode).toBe(401);
    await app.close();
  });

  it("returns 401 for GET /v1/me/usage without a token", async () => {
    const app = await buildApp();
    const response = await app.inject({
      method: "GET",
      url: "/v1/me/usage",
    });
    expect(response.statusCode).toBe(401);
    await app.close();
  });
});
