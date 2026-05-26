import { describe, expect, it, vi } from "vitest";
import { buildApp } from "../app.js";
import { newId } from "../lib/auth-middleware.js";
import { agents } from "../db/schema.js";
import { CapturingPasswordResetMailer } from "../modules/auth/password-reset-mailer.js";

const integrationEnabled = process.env["INTEGRATION_TEST"] === "1";

async function registerAndLogin(app: Awaited<ReturnType<typeof buildApp>>) {
  const email = `concurrent-${Date.now()}@example.com`;
  const register = await app.inject({
    method: "POST",
    url: "/v1/auth/register",
    payload: {
      email,
      password: "secure-password-123",
      locale: "en",
    },
  });
  expect(register.statusCode).toBe(201);
  const { accessToken } = register.json() as { accessToken: string };
  const me = await app.inject({
    method: "GET",
    url: "/v1/me",
    headers: { authorization: `Bearer ${accessToken}` },
  });
  expect(me.statusCode).toBe(200);
  const userId = (me.json() as { id: string }).id;
  return { accessToken, userId };
}

describe.skipIf(!integrationEnabled)("concurrent run creation", () => {
  it("allows only one active run per agent for parallel POSTs", async () => {
    const runQueue = {
      add: vi.fn().mockResolvedValue(undefined),
      close: vi.fn().mockResolvedValue(undefined),
    };
    const app = await buildApp({ runQueue: runQueue as never });
    const { accessToken, userId } = await registerAndLogin(app);
    const agentId = newId();
    await app.deps.db.insert(agents).values({
      id: agentId,
      userId,
      cursorAgentId: "cursor-agent-test",
      repoUrl: "https://github.com/org/repo",
      baseBranch: "main",
      title: "Test agent",
      defaultModel: "composer-2.5",
      defaultMode: "agent",
    });

    const [first, second] = await Promise.all([
      app.inject({
        method: "POST",
        url: `/v1/agents/${agentId}/runs`,
        headers: {
          authorization: `Bearer ${accessToken}`,
          "idempotency-key": "key-a",
        },
        payload: { prompt: "first prompt" },
      }),
      app.inject({
        method: "POST",
        url: `/v1/agents/${agentId}/runs`,
        headers: {
          authorization: `Bearer ${accessToken}`,
          "idempotency-key": "key-b",
        },
        payload: { prompt: "second prompt" },
      }),
    ]);

    const statuses = [first.statusCode, second.statusCode].sort((a, b) => a - b);
    expect(statuses).toEqual([201, 409]);
    expect(runQueue.add).toHaveBeenCalledTimes(1);
    await app.close();
  });
});

describe.skipIf(!integrationEnabled)("concurrent refresh rotation", () => {
  it("rejects reuse when two refresh requests race with the same token", async () => {
    const app = await buildApp();
    const email = `refresh-${Date.now()}@example.com`;
    const register = await app.inject({
      method: "POST",
      url: "/v1/auth/register",
      payload: {
        email,
        password: "secure-password-123",
        locale: "en",
      },
    });
    const { refreshToken } = register.json() as { refreshToken: string };

    const [first, second] = await Promise.all([
      app.inject({
        method: "POST",
        url: "/v1/auth/refresh",
        payload: { refreshToken },
      }),
      app.inject({
        method: "POST",
        url: "/v1/auth/refresh",
        payload: { refreshToken },
      }),
    ]);

    const statuses = [first.statusCode, second.statusCode].sort((a, b) => a - b);
    expect(statuses).toEqual([200, 401]);
    await app.close();
  });
});

describe.skipIf(!integrationEnabled)("password reset flow", () => {
  it("resets password via forgot-password and rejects token reuse", async () => {
    const mailer = new CapturingPasswordResetMailer();
    const app = await buildApp({ passwordResetMailer: mailer });
    const email = `reset-${Date.now()}@example.com`;
    const register = await app.inject({
      method: "POST",
      url: "/v1/auth/register",
      payload: {
        email,
        password: "secure-password-123",
        locale: "en",
      },
    });
    expect(register.statusCode).toBe(201);

    const forgot = await app.inject({
      method: "POST",
      url: "/v1/auth/forgot-password",
      payload: { email },
    });
    expect(forgot.statusCode).toBe(202);
    expect(forgot.json()).toEqual({ accepted: true });
    expect(mailer.sent).toHaveLength(1);

    const resetUrl = new URL(mailer.sent[0]!.resetUrl);
    const token = resetUrl.searchParams.get("token");
    expect(token).toBeTruthy();

    const reset = await app.inject({
      method: "POST",
      url: "/v1/auth/reset-password",
      payload: {
        token,
        password: "brand-new-password-9",
      },
    });
    expect(reset.statusCode).toBe(204);

    const reuse = await app.inject({
      method: "POST",
      url: "/v1/auth/reset-password",
      payload: {
        token,
        password: "another-password-9",
      },
    });
    expect(reuse.statusCode).toBe(400);

    const loginOld = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email, password: "secure-password-123" },
    });
    expect(loginOld.statusCode).toBe(401);

    const loginNew = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email, password: "brand-new-password-9" },
    });
    expect(loginNew.statusCode).toBe(200);
    await app.close();
  });
});
