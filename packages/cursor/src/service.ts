import { eq } from "drizzle-orm";
import { Agent, Cursor } from "@cursor/sdk";
import type { RunEvent } from "@cursimob/contracts";
import type { AppError, CryptoService, Result } from "@cursimob/shared";
import {
  err,
  ok,
  buildTerminalEvents,
  mapInteractionUpdate,
  mapSdkMessage,
  normalizeUsageRecord,
  usageTokensFromRunEvent,
  type PersistContext,
} from "@cursimob/shared";
import type { Database } from "@cursimob/db";
import { cursorKeys } from "@cursimob/db";
import { isCursorSdkRunMode } from "./run-modes.js";
import { isAgentNotFoundError, mapCursorError } from "./errors.js";

export interface ModelItem {
  id: string;
  displayName: string;
  description?: string;
  parameters?: Array<{
    id: string;
    displayName?: string;
    values: Array<{ value: string; displayName?: string }>;
  }>;
}

export interface CreateAgentInput {
  apiKey: string;
  title?: string;
  repoUrl: string;
  baseBranch: string;
  defaultModel?: string;
  defaultParams?: Array<{ id: string; value: string }>;
  defaultMode?: RunMode;
  multiRepo?: boolean;
  repos?: Array<{ url: string; startingRef: string }>;
}

export type RunMode = "agent" | "plan" | "ask" | "debug";

export interface RunImageInput {
  data: string;
  mimeType: string;
}

export interface RunSkillDefinition {
  description: string;
  prompt: string;
}

type CloudAgent = Awaited<ReturnType<typeof Agent.create>>;

export interface CreateAgentOutput {
  cursorAgentId: string;
  title: string;
  agent: CloudAgent;
}

export interface OpenAgentOutput {
  cursorAgentId: string;
  agent: CloudAgent;
}

export interface StartRunInput {
  apiKey: string;
  cursorAgentId: string;
  prompt: string;
  model?: string;
  params?: Array<{ id: string; value: string }>;
  mode: RunMode;
  images?: RunImageInput[];
  skills?: Record<string, RunSkillDefinition>;
  onEvent: (event: RunEvent) => Promise<void>;
  onCursorRunId?: (cursorRunId: string) => Promise<void>;
  shouldCancel: () => Promise<boolean>;
  recreateAgentIfMissing?: () => Promise<Result<OpenAgentOutput>>;
}

export interface StartRunOutput {
  status: "finished" | "error" | "cancelled";
  durationMs?: number;
  git?: { branches?: Array<{ branch?: string; prUrl?: string }> };
  assistantText: string;
  planBuffer: string;
  usage?: Record<string, number>;
}

/** Sole gateway to `@cursor/sdk`. */
export class CursorService {
  constructor(private readonly crypto: CryptoService) {}

  async withUserKey<T>(
    db: Database,
    userId: string,
    fn: (apiKey: string) => Promise<T>,
  ): Promise<Result<T>> {
    const row = await db.query.cursorKeys.findFirst({
      where: eq(cursorKeys.userId, userId),
    });
    if (!row?.valid) {
      return err({
        code: "validation_error",
        message: "Cursor API key not configured",
        retryable: false,
      });
    }
    try {
      const apiKey = this.crypto.decrypt(row);
      return ok(await fn(apiKey));
    } catch (e) {
      if (isAppError(e)) {
        return err(e);
      }
      return err(mapCursorError(e));
    }
  }

  async validateKey(apiKey: string): Promise<Result<{ apiKeyName: string }>> {
    try {
      const me = await Cursor.me({ apiKey });
      return ok({ apiKeyName: me.apiKeyName });
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async listModels(apiKey: string): Promise<Result<ModelItem[]>> {
    try {
      const models = await Cursor.models.list({ apiKey });
      return ok(
        models.map((m) => ({
          id: m.id,
          displayName: m.displayName,
          description: m.description,
          parameters: m.parameters?.map((p) => ({
            id: p.id,
            displayName: p.displayName,
            values: p.values,
          })),
        })),
      );
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async listRepositories(
    apiKey: string,
  ): Promise<Result<Array<{ url: string }>>> {
    try {
      const repos = await Cursor.repositories.list({ apiKey });
      return ok(repos.map((r) => ({ url: r.url })));
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async createAgent(
    input: CreateAgentInput,
  ): Promise<Result<CreateAgentOutput>> {
    try {
      const repos =
        input.multiRepo && input.repos?.length
          ? input.repos
          : [{ url: input.repoUrl, startingRef: input.baseBranch }];
      const agent = await Agent.create({
        apiKey: input.apiKey,
        name: input.title,
        model: input.defaultModel
          ? { id: input.defaultModel, params: input.defaultParams }
          : undefined,
        cloud: { repos, autoCreatePR: true },
        ...(input.defaultMode && isCursorSdkRunMode(input.defaultMode)
          ? { mode: input.defaultMode }
          : {}),
      } as Parameters<typeof Agent.create>[0]);
      return ok({
        cursorAgentId: agent.agentId,
        title: input.title ?? "Agent",
        agent,
      });
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async archiveAgent(
    apiKey: string,
    cursorAgentId: string,
  ): Promise<Result<void>> {
    try {
      await Agent.archive(cursorAgentId, { apiKey });
      return ok(undefined);
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async getRun(
    apiKey: string,
    cursorAgentId: string,
    cursorRunId: string,
  ): Promise<Result<{ status: string }>> {
    try {
      const run = await Agent.getRun(cursorRunId, {
        runtime: "cloud",
        agentId: cursorAgentId,
        apiKey,
      });
      return ok({ status: run.status });
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async cancelRun(
    apiKey: string,
    cursorAgentId: string,
    cursorRunId: string,
  ): Promise<Result<void>> {
    try {
      const run = await Agent.getRun(cursorRunId, {
        runtime: "cloud",
        agentId: cursorAgentId,
        apiKey,
      });
      await run.cancel();
      return ok(undefined);
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  /** Runs a prompt on a cloud agent and streams normalized events. */
  async startRun(input: StartRunInput): Promise<Result<StartRunOutput>> {
    const opened = await this.openAgentForRun(input);
    if (!opened.ok) {
      return opened;
    }

    let activeAgent = opened.value.agent;
    try {
      try {
        return await this.executeRun(activeAgent, input);
      } catch (e) {
        const mapped = mapCursorError(e);
        if (!isAgentNotFoundError(mapped) || !input.recreateAgentIfMissing) {
          return err(mapped);
        }
        activeAgent.close();
        const recreated = await input.recreateAgentIfMissing();
        if (!recreated.ok) {
          return err(recreated.error);
        }
        activeAgent = recreated.value.agent;
        return await this.executeRun(activeAgent, {
          ...input,
          cursorAgentId: recreated.value.cursorAgentId,
          recreateAgentIfMissing: undefined,
        });
      }
    } finally {
      activeAgent.close();
    }
  }

  private async openAgentForRun(
    input: StartRunInput,
  ): Promise<Result<OpenAgentOutput>> {
    try {
      const agent = await Agent.resume(input.cursorAgentId, {
        apiKey: input.apiKey,
      });
      return ok({ cursorAgentId: input.cursorAgentId, agent });
    } catch (e) {
      const mapped = mapCursorError(e);
      if (isAgentNotFoundError(mapped) && input.recreateAgentIfMissing) {
        return input.recreateAgentIfMissing();
      }
      return err(mapped);
    }
  }

  private async executeRun(
    agent: CloudAgent,
    input: StartRunInput,
  ): Promise<Result<StartRunOutput>> {
    const ctx: PersistContext = {
      mode: input.mode,
      planBuffer: "",
      assistantBuffer: "",
    };
    let capturedUsage: Record<string, number> | undefined;

    const sendOptions: Record<string, unknown> = {
      onDelta: async ({ update }: { update: unknown }) => {
        for (const event of mapInteractionUpdate(
          update as Record<string, unknown>,
          ctx,
        )) {
          if (event.type === "usage") {
            const normalized = usageTokensFromRunEvent(event);
            if (normalized) {
              capturedUsage = {
                inputTokens: normalized.inputTokens,
                outputTokens: normalized.outputTokens,
                cacheReadTokens: normalized.cacheReadTokens ?? 0,
                cacheWriteTokens: normalized.cacheWriteTokens ?? 0,
              };
            }
          }
          await input.onEvent(event);
        }
      },
    };
    if (input.model) {
      sendOptions["model"] = { id: input.model, params: input.params };
    }
    if (isCursorSdkRunMode(input.mode)) {
      sendOptions["mode"] = input.mode;
    }
    if (input.skills && Object.keys(input.skills).length > 0) {
      sendOptions["agents"] = input.skills;
    }

    const message =
      input.images && input.images.length > 0
        ? {
            text: input.prompt,
            images: input.images.map((image) => ({
              data: image.data,
              mimeType: image.mimeType,
            })),
          }
        : input.prompt;

    const run = await agent.send(message, sendOptions as never);
    if (input.onCursorRunId) {
      await input.onCursorRunId(run.id);
    }

    let cancelled = false;

    const streamTask = (async () => {
      try {
        for await (const event of run.stream()) {
          if (cancelled) {
            break;
          }
          const record = event as unknown as Record<string, unknown>;
          for (const mapped of mapSdkMessage(record, ctx)) {
            await input.onEvent(mapped);
          }
        }
      } catch (e) {
        if (cancelled) {
          return;
        }
        throw e;
      }
    })();

    const cancelTask = (async () => {
      while (!(await input.shouldCancel())) {
        await sleep(1_000);
      }
      cancelled = true;
      await run.cancel();
    })();

    await Promise.race([streamTask, cancelTask]);
    await streamTask;

    if (cancelled) {
      return ok({
        status: "cancelled",
        assistantText: ctx.assistantBuffer,
        planBuffer: ctx.planBuffer,
      });
    }

    const result = await run.wait();
    const resultRecord = result as unknown as Record<string, unknown>;
    const waitUsage = normalizeUsageRecord(
      resultRecord["usage"] ?? resultRecord["tokenUsage"],
    );
    if (waitUsage) {
      capturedUsage = {
        inputTokens: waitUsage.inputTokens,
        outputTokens: waitUsage.outputTokens,
        cacheReadTokens: waitUsage.cacheReadTokens ?? 0,
        cacheWriteTokens: waitUsage.cacheWriteTokens ?? 0,
      };
    }

    for (const event of buildTerminalEvents({
      mode: input.mode,
      planBuffer: ctx.planBuffer,
      git: result.git as StartRunOutput["git"],
      usage: capturedUsage,
    })) {
      await input.onEvent(event);
    }

    await input.onEvent({
      type: "status",
      state: result.status === "error" ? "error" : "done",
    });

    return ok({
      status: result.status,
      durationMs: result.durationMs,
      git: result.git as StartRunOutput["git"],
      assistantText: ctx.assistantBuffer,
      planBuffer: ctx.planBuffer,
      usage: capturedUsage,
    });
  }
}

function isAppError(value: unknown): value is AppError {
  return (
    typeof value === "object" &&
    value !== null &&
    "code" in value &&
    "message" in value &&
    "retryable" in value
  );
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}
