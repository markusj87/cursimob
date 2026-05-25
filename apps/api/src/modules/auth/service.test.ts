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

  const db = {
    query: {
      refreshTokens: { findFirst: refreshFindFirst },
      users: { findFirst: usersFindFirst },
    },
    update,
    insert,
  } as unknown as Database;

  return {
    db,
    refreshFindFirst,
    usersFindFirst,
    update,
    insert,
    updateWhere,
    insertValues,
  };
}

describe("AuthService.rotateRefresh", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("returns null for unknown refresh tokens", async () => {
    const { db, refreshFindFirst } = createMockDb();
    refreshFindFirst.mockResolvedValue(undefined);
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "missing" });
    expect(result).toBeNull();
  });

  it("revokes all sessions when a revoked token is reused", async () => {
    const { db, refreshFindFirst, update } = createMockDb();
    refreshFindFirst.mockResolvedValue({
      id: "token-1",
      userId: "user-1",
      revokedAt: new Date(),
      expiresAt: new Date(Date.now() + 60_000),
    });
    const service = new AuthService(db, mockConfig);
    const revokeAll = vi.spyOn(service, "revokeAll").mockResolvedValue();
    const result = await service.rotateRefresh({ refreshToken: "reused" });
    expect(result).toBeNull();
    expect(revokeAll).toHaveBeenCalledWith("user-1");
  });

  it("returns null for expired refresh tokens", async () => {
    const { db, refreshFindFirst } = createMockDb();
    refreshFindFirst.mockResolvedValue({
      id: "token-1",
      userId: "user-1",
      revokedAt: null,
      expiresAt: new Date(Date.now() - 60_000),
    });
    const service = new AuthService(db, mockConfig);
    const result = await service.rotateRefresh({ refreshToken: "expired" });
    expect(result).toBeNull();
  });

  it("rotates valid refresh tokens", async () => {
    const { db, refreshFindFirst, usersFindFirst, insertValues } =
      createMockDb();
    refreshFindFirst.mockResolvedValue({
      id: "token-1",
      userId: "user-1",
      revokedAt: null,
      expiresAt: new Date(Date.now() + 60_000),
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
