import { describe, expect, it } from "vitest";
import { finalizeCancelledRun } from "./run-finalize.js";

describe("finalizeCancelledRun", () => {
  it("marks run done and publishes status event", async () => {
    const updates: unknown[] = [];
    const inserts: unknown[] = [];
    const published: unknown[] = [];

    const deps = {
      db: {
        update: () => ({
          set: () => ({
            where: async () => {
              updates.push("run");
            },
          }),
        }),
        insert: () => ({
          values: async (row: unknown) => {
            inserts.push(row);
          },
        }),
        query: {
          runEvents: {
            findMany: async () => [{ seq: 2 }],
          },
        },
      },
      publisher: {
        publish: async (_runId: string, payload: unknown) => {
          published.push(payload);
        },
      },
    };

    await finalizeCancelledRun(deps as never, "run-1", "agent");

    expect(updates).toHaveLength(1);
    expect(inserts).toHaveLength(1);
    expect(published).toHaveLength(1);
  });
});
