import { describe, expect, it, vi, beforeEach } from "vitest";
import type { Database } from "../../db/index.js";
import { AuthService } from "./service.js";
import { CapturingPasswordResetMailer } from "./password-reset-mailer.js";

const mockConfig = {
  JWT_REFRESH_TTL_DAYS: 7,
  JWT_ACCESS_TTL_SECONDS: 900,
  PASSWORD_RESET_TTL_MINUTES: 60,
  APP_PUBLIC_URL: "http://localhost:3000",
} as never;

function createPasswordResetDb() {
  const usersFindFirst = vi.fn();
  const passwordResetFindFirst = vi.fn();
  const updateWhere = vi.fn().mockResolvedValue(undefined);
  const updateSet = vi.fn().mockReturnValue({ where: updateWhere });
  const update = vi.fn().mockReturnValue({ set: updateSet });
  const insertValues = vi.fn().mockResolvedValue(undefined);
  const insert = vi.fn().mockReturnValue({ values: insertValues });
  const execute = vi.fn().mockResolvedValue(undefined);
  const transaction = vi.fn(
    async (fn: (tx: Database) => Promise<unknown>) =>
      fn({
        update,
        insert,
        query: {
          passwordResetTokens: { findFirst: passwordResetFindFirst },
          users: { findFirst: usersFindFirst },
        },
      } as unknown as Database),
  );

  const db = {
    query: {
      users: { findFirst: usersFindFirst },
      passwordResetTokens: { findFirst: passwordResetFindFirst },
    },
    update,
    insert,
    execute,
    transaction,
  } as unknown as Database;

  return {
    db,
    usersFindFirst,
    passwordResetFindFirst,
    insertValues,
    update,
    transaction,
  };
}

describe("AuthService password reset", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("creates a reset token and sends email for known users", async () => {
    const mailer = new CapturingPasswordResetMailer();
    const { db, usersFindFirst, insertValues } = createPasswordResetDb();
    usersFindFirst.mockResolvedValue({
      id: "user-1",
      email: "user@example.com",
    });
    const service = new AuthService(db, mockConfig, mailer);

    await service.requestPasswordReset({ email: "user@example.com" });

    expect(insertValues).toHaveBeenCalled();
    expect(mailer.sent).toHaveLength(1);
    expect(mailer.sent[0]?.email).toBe("user@example.com");
    expect(mailer.sent[0]?.resetUrl).toContain("token=");
  });

  it("does not send email for unknown users", async () => {
    const mailer = new CapturingPasswordResetMailer();
    const { db, usersFindFirst } = createPasswordResetDb();
    usersFindFirst.mockResolvedValue(undefined);
    const service = new AuthService(db, mockConfig, mailer);

    await service.requestPasswordReset({ email: "missing@example.com" });

    expect(mailer.sent).toHaveLength(0);
  });

  it("resets password with a valid token", async () => {
    const { db, passwordResetFindFirst, transaction } = createPasswordResetDb();
    passwordResetFindFirst.mockResolvedValue({
      id: "reset-1",
      userId: "user-1",
      expiresAt: new Date(Date.now() + 60_000),
      usedAt: null,
    });
    const service = new AuthService(
      db,
      mockConfig,
      new CapturingPasswordResetMailer(),
    );
    const result = await service.resetPassword({
      token: "valid-reset-token",
      password: "new-password-123",
    });
    expect(result).toEqual({ ok: true });
    expect(transaction).toHaveBeenCalled();
  });

  it("rejects invalid reset tokens", async () => {
    const { db, passwordResetFindFirst } = createPasswordResetDb();
    passwordResetFindFirst.mockResolvedValue(undefined);
    const service = new AuthService(
      db,
      mockConfig,
      new CapturingPasswordResetMailer(),
    );
    const result = await service.resetPassword({
      token: "missing-token",
      password: "new-password-123",
    });
    expect(result).toEqual({ ok: false, reason: "invalid" });
  });

  it("rejects expired reset tokens", async () => {
    const { db, passwordResetFindFirst } = createPasswordResetDb();
    passwordResetFindFirst.mockResolvedValue({
      id: "reset-1",
      userId: "user-1",
      expiresAt: new Date(Date.now() - 60_000),
      usedAt: null,
    });
    const service = new AuthService(
      db,
      mockConfig,
      new CapturingPasswordResetMailer(),
    );
    const result = await service.resetPassword({
      token: "expired-reset-token",
      password: "new-password-123",
    });
    expect(result).toEqual({ ok: false, reason: "invalid" });
  });

  it("rejects already-used reset tokens", async () => {
    const { db, passwordResetFindFirst } = createPasswordResetDb();
    passwordResetFindFirst.mockResolvedValue(undefined);
    const service = new AuthService(
      db,
      mockConfig,
      new CapturingPasswordResetMailer(),
    );
    const result = await service.resetPassword({
      token: "used-reset-token",
      password: "new-password-123",
    });
    expect(result).toEqual({ ok: false, reason: "invalid" });
  });
});
