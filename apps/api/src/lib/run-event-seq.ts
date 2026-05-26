import { sql } from "drizzle-orm";
import type { Database } from "../db/index.js";

/** Allocates the next monotonic sequence number for a run's event stream. */
export async function allocateRunEventSeq(
  db: Database,
  runId: string,
): Promise<number> {
  const result = await db.execute(sql`
    INSERT INTO run_event_seq (run_id, next_seq)
    VALUES (${runId}, 1)
    ON CONFLICT (run_id) DO UPDATE
      SET next_seq = run_event_seq.next_seq + 1
    RETURNING next_seq
  `);
  return Number((result.rows[0] as { next_seq: number }).next_seq);
}
