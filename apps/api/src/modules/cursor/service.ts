import { eq } from "drizzle-orm";
import { Agent, Cursor } from "@cursor/sdk";
import type { AppError, Result } from "@cursimob/shared";
import { err, ok } from "@cursimob/shared";
import type { Database } from "../../db/index.js";
import { cursorKeys } from "../../db/schema.js";
import type { CryptoService } from "../keys/crypto.js";
import { mapCursorError } from "./errors.js";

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
  defaultMode?: "agent" | "plan";
}

/** Sole gateway to `@cursor/sdk`; all cloud agent operations go through here. */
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

  async createAgent(input: CreateAgentInput): Promise<
    Result<{ cursorAgentId: string; title: string }>
  > {
    try {
      const agent = await Agent.create({
        apiKey: input.apiKey,
        name: input.title,
        model: input.defaultModel
          ? { id: input.defaultModel, params: input.defaultParams }
          : undefined,
        cloud: {
          repos: [{ url: input.repoUrl, startingRef: input.baseBranch }],
          autoCreatePR: true,
        },
        ...(input.defaultMode ? { mode: input.defaultMode } : {}),
      } as Parameters<typeof Agent.create>[0]);
      return ok({
        cursorAgentId: agent.agentId,
        title: input.title ?? "Agent",
      });
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async archiveAgent(apiKey: string, cursorAgentId: string): Promise<Result<void>> {
    try {
      await Agent.archive(cursorAgentId, { apiKey });
      return ok(undefined);
    } catch (e) {
      return err(mapCursorError(e));
    }
  }

  async resumeAgent(apiKey: string, cursorAgentId: string) {
    try {
      return ok(await Agent.resume(cursorAgentId, { apiKey }));
    } catch (e) {
      return err(mapCursorError(e));
    }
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
