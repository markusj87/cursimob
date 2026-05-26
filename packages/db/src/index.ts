import { drizzle } from "drizzle-orm/node-postgres";
import pg from "pg";
import type { ConnectionOptions } from "node:tls";
import * as schema from "./schema.js";

/** Shared Postgres pool factory. */
export function createDb(
  connectionString: string,
  options?: { ssl?: false | ConnectionOptions; max?: number },
) {
  const pool = new pg.Pool({
    connectionString,
    max: options?.max ?? 10,
    ssl: options?.ssl,
  });
  return drizzle(pool, { schema });
}

export type Database = ReturnType<typeof createDb>;
export * from "./schema.js";
