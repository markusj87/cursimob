import { eq } from "drizzle-orm";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import type { RunEvent } from "@cursimob/contracts";
import type { AppDeps } from "../app.js";
import { runEvents, runs } from "../db/schema.js";

/** Marks a run cancelled and emits a terminal status event. */
export async function finalizeCancelledRun(
  deps: AppDeps,
  runId: string,
  mode: string,
): Promise<void> {
  await deps.db
    .update(runs)
    .set({ status: "done", finishedAt: new Date() })
    .where(eq(runs.id, runId));
  await publishStatusEvent(deps, runId, "done", mode);
}

async function publishStatusEvent(
  deps: AppDeps,
  runId: string,
  state: "done" | "error" | "running",
  mode: string,
): Promise<void> {
  const seq = (await nextSeq(deps, runId)) + 1;
  const event: RunEvent = {
    type: "status",
    state,
    mode: mode as "agent" | "plan",
  };
  await deps.db.insert(runEvents).values({
    runId,
    seq,
    type: "status",
    payload: event,
  });
  await deps.publisher.publish(
    runId,
    runEventEnvelopeSchema.parse({ seq, event }),
  );
}

async function nextSeq(deps: AppDeps, runId: string): Promise<number> {
  const rows = await deps.db.query.runEvents.findMany({
    where: eq(runEvents.runId, runId),
    orderBy: (e, { desc }) => [desc(e.seq)],
    limit: 1,
  });
  return rows[0]?.seq ?? 0;
}
