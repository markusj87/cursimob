import { eq } from "drizzle-orm";
import type { Database } from "../db/index.js";
import { auditLog } from "../db/schema.js";
import { newId } from "./auth-middleware.js";

/** Writes an append-only audit record without secrets. */
export async function writeAudit(
  db: Database,
  entry: {
    userId?: string;
    action: string;
    ip?: string;
    userAgent?: string;
    payload?: Record<string, unknown>;
  },
): Promise<void> {
  await db.insert(auditLog).values({
    id: newId(),
    userId: entry.userId ?? null,
    action: entry.action,
    ip: entry.ip ?? null,
    userAgent: entry.userAgent ?? null,
    payload: entry.payload ?? null,
  });
}
