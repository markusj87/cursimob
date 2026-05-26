import { and, asc, desc, eq, inArray } from "drizzle-orm";
import type { RunEvent } from "@cursimob/contracts";
import type { AppDeps } from "../../app.js";
import { agents, runEvents, runs } from "../../db/schema.js";
import { buildChatHistoryTurn } from "./chat-history.js";

const HISTORY_RUN_LIMIT = 50;
const TERMINAL_STATUSES = ["done", "error"] as const;

/** Loads completed agent runs as chat turns in one round trip. */
export async function loadAgentChatHistory(
  deps: AppDeps,
  userId: string,
  agentId: string,
) {
  const agent = await deps.db.query.agents.findFirst({
    where: and(eq(agents.id, agentId), eq(agents.userId, userId)),
  });
  if (!agent) {
    return null;
  }

  const completedRuns = await deps.db.query.runs.findMany({
    where: and(
      eq(runs.agentId, agentId),
      inArray(runs.status, [...TERMINAL_STATUSES]),
    ),
    orderBy: [desc(runs.createdAt)],
    limit: HISTORY_RUN_LIMIT,
    columns: {
      id: true,
      prompt: true,
    },
  });

  if (completedRuns.length === 0) {
    return { items: [] };
  }

  const chronological = [...completedRuns].reverse();
  const runIds = chronological.map((row) => row.id);
  const events = await deps.db.query.runEvents.findMany({
    where: inArray(runEvents.runId, runIds),
    orderBy: [asc(runEvents.seq)],
    columns: {
      runId: true,
      payload: true,
    },
  });

  const eventsByRunId = new Map<string, RunEvent[]>();
  for (const event of events) {
    const list = eventsByRunId.get(event.runId) ?? [];
    list.push(event.payload as RunEvent);
    eventsByRunId.set(event.runId, list);
  }

  const items = [];
  for (const run of chronological) {
    const turn = buildChatHistoryTurn(
      run.prompt,
      eventsByRunId.get(run.id) ?? [],
    );
    if (turn) {
      items.push(turn);
    }
  }

  return { items };
}
