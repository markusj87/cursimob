import { eq } from "drizzle-orm";
import type { Database } from "../../db/index.js";
import { cursorKeys } from "../../db/schema.js";
import type { CryptoService } from "./crypto.js";
import type { CursorService } from "../cursor/service.js";
import { writeAudit } from "../../lib/audit.js";

export class KeysService {
  constructor(
    private readonly db: Database,
    private readonly crypto: CryptoService,
    private readonly cursor: CursorService,
  ) {}

  async saveKey(input: {
    userId: string;
    cursorApiKey: string;
    ip?: string;
    userAgent?: string;
  }): Promise<
    | { ok: true; maskedSuffix: string; valid: boolean; validatedAt: Date }
    | { ok: false; code: string; message: string }
  > {
    const validation = await this.cursor.validateKey(input.cursorApiKey);
    if (!validation.ok) {
      return {
        ok: false,
        code: validation.error.code,
        message: validation.error.message,
      };
    }
    const enc = this.crypto.encrypt(input.cursorApiKey);
    const now = new Date();
    await this.db
      .insert(cursorKeys)
      .values({
        userId: input.userId,
        ...enc,
        maskedSuffix: this.crypto.maskSuffix(input.cursorApiKey),
        valid: true,
        validatedAt: now,
      })
      .onConflictDoUpdate({
        target: cursorKeys.userId,
        set: {
          ...enc,
          maskedSuffix: this.crypto.maskSuffix(input.cursorApiKey),
          valid: true,
          validatedAt: now,
        },
      });
    await writeAudit(this.db, {
      userId: input.userId,
      action: "key_saved",
      ip: input.ip,
      userAgent: input.userAgent,
    });
    return {
      ok: true,
      maskedSuffix: this.crypto.maskSuffix(input.cursorApiKey),
      valid: true,
      validatedAt: now,
    };
  }

  async getStatus(userId: string) {
    const row = await this.db.query.cursorKeys.findFirst({
      where: eq(cursorKeys.userId, userId),
    });
    if (!row) {
      return { maskedSuffix: "", valid: false, validatedAt: null };
    }
    return {
      maskedSuffix: row.maskedSuffix,
      valid: row.valid,
      validatedAt: row.validatedAt,
    };
  }

  async deleteKey(input: {
    userId: string;
    ip?: string;
    userAgent?: string;
  }): Promise<void> {
    await this.db.delete(cursorKeys).where(eq(cursorKeys.userId, input.userId));
    await writeAudit(this.db, {
      userId: input.userId,
      action: "key_deleted",
      ip: input.ip,
      userAgent: input.userAgent,
    });
  }
}
