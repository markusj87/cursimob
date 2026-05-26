import { describe, expect, it } from "vitest";
import { buildApp } from "../app.js";

describe("health routes", () => {
  it("returns ok from /healthz", async () => {
    const app = await buildApp();
    const response = await app.inject({ method: "GET", url: "/healthz" });
    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: "ok" });
    await app.close();
  });

  it("exposes prometheus metrics", async () => {
    const app = await buildApp();
    await app.inject({ method: "GET", url: "/healthz" });
    const response = await app.inject({ method: "GET", url: "/metrics" });
    expect(response.statusCode).toBe(200);
    expect(response.headers["content-type"]).toContain("text/plain");
    expect(response.body).toContain("http_requests_total");
    await app.close();
  });
});
