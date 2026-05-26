import { describe, expect, it, vi, beforeEach } from "vitest";
import type { Database } from "../../db/index.js";
import { AuthService } from "./service.js";

const mockConfig = {
  JWT_REFRESH_TTL_DAYS: 7,
  JWT_ACCESS_TTL_SECONDS: 900,
} as never;

function createMockDb() {
  const refreshFindFirst = vi.fn();
  const usersFindFirst = vi.fn();
  const updateWhere = vi.fn().mockResolvedValue(undefined);
  const updateSet = vi.fn().mockReturnValue({ where: updateWhere });
  const update = vi.fn().mockReturnValue({ set: updateSet });
  const insertValues = vi.fn().mockResolvedValue(undefined);
  const insert = vi.fn().mockReturnValue({ values: insertValues });
  const deleteWhere = vi.fn().mockResolvedValue(undefined);
  const deleteFn = vi.fn().mockReturnValue({ where: deleteWhere });
  const execute = vi.fn();

  const tx = {
    query: {
      refreshTokens: { findFirst: refreshFindFirst },
      users: { findFirst: usersFindFirst },
    },
    update,
    insert,
    execute,
  };

  const transaction = vi.fn(
    async (fn: (inner: typeof tx) => Promise<unknown>) => fn(tx),
  );

  const db = {
    query: {
      refreshTokens: { findFirst: refreshFindFirst },
      users: { findFirst: usersFindFirst },
    },
    update,
    insert,
    delete: deleteFn,
    execute,
    transaction,
  } as unknown as Database;

  return {
    db,
    tx,
    refreshFindFirst,
    usersFindFirst,
    update,
    insert,
    updateWhere,
    insertValues,
    deleteFn,
    deleteWhere,
    execute,
    transaction,
  };
}

describe("AuthService.rotateRefresh", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("returns null for unknown refresh tokens", async () => {
    const { db, execute, transaction } = createMockDb();
    execute.mockResolvedValue({ rows: [] });
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "missing" });
    expect(result).toBeNull();
    expect(transaction).toHaveBeenCalled();
  });

  it("revokes all sessions when a revoked token is reused", async () => {
    const { db, execute, update } = createMockDb();
    execute.mockResolvedValue({
      rows: [
        {
          id: "token-1",
          user_id: "user-1",
          revoked_at: new Date(),
          expires_at: new Date(Date.now() + 60_000),
        },
      ],
    });
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "reused" });
    expect(result).toBeNull();
    expect(update).toHaveBeenCalled();
  });

  it("returns null for expired refresh tokens", async () => {
    const { db, execute } = createMockDb();
    execute.mockResolvedValue({
      rows: [
        {
          id: "token-1",
          user_id: "user-1",
          revoked_at: null,
          expires_at: new Date(Date.now() - 60_000),
        },
      ],
    });
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "expired" });
    expect(result).toBeNull();
  });

  it("rotates valid refresh tokens", async () => {
    const { db, execute, usersFindFirst, insertValues } = createMockDb();
    execute.mockResolvedValue({
      rows: [
        {
          id: "token-1",
          user_id: "user-1",
          revoked_at: null,
          expires_at: new Date(Date.now() + 60_000),
        },
      ],
    });
    usersFindFirst.mockResolvedValue({
      id: "user-1",
      email: "user@example.com",
    });
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "valid" });
    expect(result).toMatchObject({
      userId: "user-1",
      email: "user@example.com",
    });
    expect(result?.newRefresh).toEqual(expect.any(String));
    expect(insertValues).toHaveBeenCalled();
  });
});

describe("AuthService.deleteAccount", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("returns invalid when the password is wrong", async () => {
    const { db, usersFindFirst } = createMockDb();
    usersFindFirst.mockResolvedValue({
      id: "user-1",
      email: "user@example.com",
      passwordHash: await import("argon2").then((a) =>
        a.hash("correct", {
          type: 2,
          memoryCost: 65536,
          timeCost: 3,
          parallelism: 1,
        }),
      ),
    });
    const service = new AuthService(db, mockConfig);
    const result = await service.deleteAccount({
      userId: "user-1",
      password: "wrong",
    });
    expect(result).toEqual({ ok: false, reason: "invalid" });
  });

  it("deletes the user when the password is valid", async () => {
    const argon2 = await import("argon2");
    const passwordHash = await argon2.hash("secret123", {
      type: argon2.argon2id,
      memoryCost: 65536,
      timeCost: 3,
      parallelism: 1,
    });
    const { db, usersFindFirst, deleteFn, deleteWhere } = createMockDb();
    usersFindFirst.mockResolvedValue({
      id: "user-1",
      email: "user@example.com",
      passwordHash,
    });
    const service = new AuthService(db, mockConfig);
    const revokeAll = vi.spyOn(service, "revokeAll").mockResolvedValue();
    const result = await service.deleteAccount({
      userId: "user-1",
      password: "secret123",
    });
    expect(result).toEqual({ ok: true });
    expect(revokeAll).toHaveBeenCalledWith("user-1");
    expect(deleteFn).toHaveBeenCalled();
    expect(deleteWhere).toHaveBeenCalled();
  });
});
