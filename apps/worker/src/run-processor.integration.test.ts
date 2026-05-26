import { describe, expect, it, vi, beforeEach } from "vitest";
import type { Redis as RedisClient } from "ioredis";
import type { CursorService } from "@cursimob/cursor";
import type { Database } from "@cursimob/db";
import type { CryptoService } from "@cursimob/shared";
import { processRunJob } from "./run-processor.js";

function createMockRedis(): RedisClient {
  const duplicate = {
    on: vi.fn(),
    subscribe: vi.fn().mockResolvedValue(undefined),
    unsubscribe: vi.fn().mockResolvedValue(undefined),
    quit: vi.fn().mockResolvedValue(undefined),
    disconnect: vi.fn(),
    status: "ready",
  };
  return {
    duplicate: vi.fn().mockReturnValue(duplicate),
    publish: vi.fn().mockResolvedValue(1),
  } as unknown as RedisClient;
}

function createMockDb(run: Record<string, unknown>) {
  const updateWhere = vi.fn().mockResolvedValue(undefined);
  const updateSet = vi.fn().mockReturnValue({ where: updateWhere });
  const update = vi.fn().mockReturnValue({ set: updateSet });
  const insertValues = vi.fn().mockResolvedValue(undefined);
  const insert = vi.fn().mockReturnValue({ values: insertValues });

  return {
    db: {
      query: {
        runs: {
          findFirst: vi.fn().mockResolvedValue(run),
        },
        agents: {
          findFirst: vi.fn().mockResolvedValue({
            id: run.agentId,
            cursorAgentId: "cursor-agent-1",
            title: "Test",
            repoUrl: "https://github.com/org/repo",
            baseBranch: "main",
            defaultModel: "composer-2.5",
            defaultParams: [],
            defaultMode: "agent",
          }),
        },
      },
      update,
      insert,
      execute: vi.fn().mockResolvedValue({ rows: [{ next_seq: 1 }] }),
    } as unknown as Database,
    update,
    insertValues,
  };
}

describe("processRunJob integration", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it("resumes an in-flight run via getRun instead of startRun", async () => {
    const run = {
      id: "run-1",
      agentId: "agent-1",
      userId: "user-1",
      status: "running",
      cursorRunId: "cursor-run-1",
      mode: "agent",
      prompt: "hello",
    };
    const { db, update } = createMockDb(run);
    const redis = createMockRedis();
    const getRun = vi
      .fn()
      .mockResolvedValue({ ok: true, value: { status: "finished" } });
    const startRun = vi.fn();
    const cursor = {
      withUserKey: vi.fn(async (_db, _userId, fn) => ({
        ok: true,
        value: await fn("api-key"),
      })),
      getRun,
      startRun,
    } as unknown as CursorService;

    await processRunJob(
      db,
      redis,
      {} as CryptoService,
      cursor,
      { runId: "run-1" },
    );

    expect(getRun).toHaveBeenCalledOnce();
    expect(startRun).not.toHaveBeenCalled();
    expect(update).toHaveBeenCalled();
  });

  it("defers startRun when running without a cursorRunId", async () => {
    const run = {
      id: "run-2",
      agentId: "agent-1",
      userId: "user-1",
      status: "running",
      cursorRunId: null,
      mode: "agent",
      prompt: "hello",
    };
    const { db } = createMockDb(run);
    const redis = createMockRedis();
    const getRun = vi.fn();
    const startRun = vi.fn();
    const cursor = {
      withUserKey: vi.fn(),
      getRun,
      startRun,
    } as unknown as CursorService;

    await processRunJob(
      db,
      redis,
      {} as CryptoService,
      cursor,
      { runId: "run-2" },
    );

    expect(getRun).not.toHaveBeenCalled();
    expect(startRun).not.toHaveBeenCalled();
    expect(cursor.withUserKey).not.toHaveBeenCalled();
  });
});
