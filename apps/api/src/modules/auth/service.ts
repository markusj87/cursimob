import * as argon2 from "argon2";
import { and, eq, isNull } from "drizzle-orm";
import type { AppConfig } from "../../config.js";
import type { Database } from "../../db/index.js";
import { refreshTokens, users } from "../../db/schema.js";
import {
  generateRefreshToken,
  hashToken,
  newId,
} from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";

const ARGON2_OPTIONS: argon2.Options = {
  type: argon2.argon2id,
  memoryCost: 65536,
  timeCost: 3,
  parallelism: 1,
};

/** Dummy hash used to equalize login timing for unknown emails. */
let dummyPasswordHash: string | null = null;

async function getDummyPasswordHash(): Promise<string> {
  if (!dummyPasswordHash) {
    dummyPasswordHash = await argon2.hash("__dummy__", ARGON2_OPTIONS);
  }
  return dummyPasswordHash;
}

export class AuthService {
  constructor(
    private readonly db: Database,
    private readonly config: AppConfig,
  ) {}

  async register(input: {
    email: string;
    password: string;
    locale?: string;
  }): Promise<{ userId: string }> {
    const passwordHash = await argon2.hash(input.password, ARGON2_OPTIONS);
    const id = newId();
    await this.db.insert(users).values({
      id,
      email: input.email.toLowerCase(),
      passwordHash,
      locale: input.locale ?? "en",
    });
    return { userId: id };
  }

  async login(input: {
    email: string;
    password: string;
    ip?: string;
    userAgent?: string;
  }): Promise<
    | { ok: true; userId: string; email: string }
    | { ok: false; reason: "invalid" }
  > {
    const user = await this.db.query.users.findFirst({
      where: eq(users.email, input.email.toLowerCase()),
    });
    const hashToVerify = user?.passwordHash ?? (await getDummyPasswordHash());
    const valid = await argon2.verify(hashToVerify, input.password);
    if (!user || !valid) {
      await writeAudit(this.db, {
        userId: user?.id,
        action: "login_failed",
        ip: input.ip,
        userAgent: input.userAgent,
        payload: user
          ? undefined
          : { email: input.email.toLowerCase() },
      });
      return { ok: false, reason: "invalid" };
    }
    await writeAudit(this.db, {
      userId: user.id,
      action: "login_success",
      ip: input.ip,
      userAgent: input.userAgent,
    });
    return { ok: true, userId: user.id, email: user.email };
  }

  async issueTokens(userId: string, _email: string): Promise<{
    accessToken: string;
    refreshToken: string;
    expiresIn: number;
  }> {
    const refreshToken = generateRefreshToken();
    const tokenHash = await hashToken(refreshToken);
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + this.config.JWT_REFRESH_TTL_DAYS);
    await this.db.insert(refreshTokens).values({
      id: newId(),
      userId,
      tokenHash,
      expiresAt,
    });
    return {
      accessToken: "",
      refreshToken,
      expiresIn: this.config.JWT_ACCESS_TTL_SECONDS,
    };
  }

  async rotateRefresh(input: {
    refreshToken: string;
    ip?: string;
    userAgent?: string;
  }): Promise<{ userId: string; email: string; newRefresh: string } | null> {
    const tokenHash = await hashToken(input.refreshToken);
    const existing = await this.db.query.refreshTokens.findFirst({
      where: eq(refreshTokens.tokenHash, tokenHash),
    });
    if (!existing) {
      return null;
    }
    if (existing.revokedAt) {
      await this.revokeAll(existing.userId);
      await writeAudit(this.db, {
        userId: existing.userId,
        action: "refresh_token_reuse",
        ip: input.ip,
        userAgent: input.userAgent,
        payload: { tokenId: existing.id },
      });
      return null;
    }
    if (existing.expiresAt <= new Date()) {
      return null;
    }
    const user = await this.db.query.users.findFirst({
      where: eq(users.id, existing.userId),
    });
    if (!user) {
      return null;
    }
    const newRefresh = generateRefreshToken();
    const newHash = await hashToken(newRefresh);
    const newIdValue = newId();
    await this.db
      .update(refreshTokens)
      .set({ revokedAt: new Date(), replacedBy: newIdValue })
      .where(eq(refreshTokens.id, existing.id));
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + this.config.JWT_REFRESH_TTL_DAYS);
    await this.db.insert(refreshTokens).values({
      id: newIdValue,
      userId: user.id,
      tokenHash: newHash,
      expiresAt,
    });
    return { userId: user.id, email: user.email, newRefresh };
  }

  async revokeAll(userId: string): Promise<void> {
    await this.db
      .update(refreshTokens)
      .set({ revokedAt: new Date() })
      .where(
        and(eq(refreshTokens.userId, userId), isNull(refreshTokens.revokedAt)),
      );
  }

  async deleteAccount(input: {
    userId: string;
    password: string;
    ip?: string;
    userAgent?: string;
  }): Promise<{ ok: true } | { ok: false; reason: "invalid" }> {
    const user = await this.db.query.users.findFirst({
      where: eq(users.id, input.userId),
    });
    if (!user) {
      return { ok: false, reason: "invalid" };
    }
    const valid = await argon2.verify(user.passwordHash, input.password);
    if (!valid) {
      await writeAudit(this.db, {
        userId: user.id,
        action: "account_delete_failed",
        ip: input.ip,
        userAgent: input.userAgent,
      });
      return { ok: false, reason: "invalid" };
    }
    await writeAudit(this.db, {
      userId: user.id,
      action: "account_deleted",
      ip: input.ip,
      userAgent: input.userAgent,
      payload: { email: user.email },
    });
    await this.revokeAll(user.id);
    await this.db.delete(users).where(eq(users.id, user.id));
    return { ok: true };
  }
}
