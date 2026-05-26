import type { FastifyInstance } from "fastify";
import type { ZodTypeProvider } from "fastify-type-provider-zod";
import { and, eq, isNull } from "drizzle-orm";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError, newId } from "../../lib/auth-middleware.js";
import { writeAudit } from "../../lib/audit.js";
import { agents } from "../../db/schema.js";
import { createAgentSchema, patchAgentSchema } from "../auth/schema.js";
import { uuidParamSchema } from "../../lib/route-params.js";
import { loadAgentChatHistory } from "./history-service.js";

/** Cloud agent session management. */
export async function registerAgentsRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  const r = app.withTypeProvider<ZodTypeProvider>();

  r.post(
    "/v1/agents",
    {
      preHandler: requireAuth,
      schema: { body: createAgentSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const body = request.body;
      const created = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const result = await deps.cursor.createAgent({
            apiKey,
            title: body.title,
            repoUrl: body.repoUrl,
            baseBranch: body.baseBranch,
            defaultModel: body.defaultModel,
            defaultParams: body.defaultParams,
            defaultMode: body.defaultMode,
          });
          if (!result.ok) {
            throw result.error;
          }
          return result.value;
        },
      );
      if (!created.ok) {
        const status =
          created.error.code === "integration_not_connected" ? 422 : 400;
        return sendError(reply, status, {
          code: created.error.code,
          message: created.error.message,
          retryable: created.error.retryable,
          details: created.error.details,
        });
      }
      const { cursorAgentId } = created.value;
      const id = newId();
      const title =
        body.title ??
        body.repoUrl.split("/").pop()?.replace(".git", "") ??
        "Agent";
      const [row] = await deps.db
        .insert(agents)
        .values({
          id,
          userId: request.userId,
          cursorAgentId,
          repoUrl: body.repoUrl,
          baseBranch: body.baseBranch,
          title,
          defaultModel: body.defaultModel ?? "composer-2.5",
          defaultParams: body.defaultParams,
          defaultMode: body.defaultMode ?? "agent",
        })
        .returning();
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "agent_created",
        payload: { agentId: id },
      });
      return reply.status(201).send(formatAgentPublic(row!));
    },
  );

  r.get(
    "/v1/agents",
    { preHandler: requireAuth },
    async (request) => {
      if (!request.userId) {
        return { items: [] };
      }
      const rows = await deps.db.query.agents.findMany({
        where: and(
          eq(agents.userId, request.userId),
          isNull(agents.archivedAt),
        ),
        orderBy: (a, { desc }) => [desc(a.createdAt)],
      });
      return { items: rows.map(formatAgentPublic) };
    },
  );

  r.get(
    "/v1/agents/:id",
    { preHandler: requireAuth, schema: { params: uuidParamSchema } },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const row = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      return formatAgentPublic(row);
    },
  );

  r.get(
    "/v1/agents/:id/history",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema },
      config: { rateLimit: { max: 30, timeWindow: "1 minute" } },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const history = await loadAgentChatHistory(deps, request.userId, id);
      if (!history) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      return history;
    },
  );

  r.patch(
    "/v1/agents/:id",
    {
      preHandler: requireAuth,
      schema: { params: uuidParamSchema, body: patchAgentSchema },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const body = request.body;
      const row = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      const [updated] = await deps.db
        .update(agents)
        .set({
          ...(body.title !== undefined ? { title: body.title } : {}),
          ...(body.defaultModel !== undefined
            ? { defaultModel: body.defaultModel }
            : {}),
          ...(body.defaultParams !== undefined
            ? { defaultParams: body.defaultParams }
            : {}),
          ...(body.defaultMode !== undefined
            ? { defaultMode: body.defaultMode }
            : {}),
        })
        .where(eq(agents.id, id))
        .returning();
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "agent_updated",
        payload: { agentId: id },
      });
      return formatAgentPublic(updated!);
    },
  );

  r.post(
    "/v1/agents/:id/repair",
    { preHandler: requireAuth, schema: { params: uuidParamSchema } },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const row = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      const repaired = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const result = await deps.cursor.createAgent({
            apiKey,
            title: row.title,
            repoUrl: row.repoUrl,
            baseBranch: row.baseBranch,
            defaultModel: row.defaultModel,
            defaultParams: row.defaultParams ?? undefined,
            defaultMode: row.defaultMode as "agent" | "plan",
          });
          if (!result.ok) {
            throw result.error;
          }
          return result.value;
        },
      );
      if (!repaired.ok) {
        const status =
          repaired.error.code === "integration_not_connected" ? 422 : 400;
        return sendError(reply, status, {
          code: repaired.error.code,
          message: repaired.error.message,
          retryable: repaired.error.retryable,
          details: repaired.error.details,
        });
      }
      const [updated] = await deps.db
        .update(agents)
        .set({ cursorAgentId: repaired.value.cursorAgentId })
        .where(eq(agents.id, id))
        .returning();
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "agent_repaired",
        payload: { agentId: id, cursorAgentId: repaired.value.cursorAgentId },
      });
      return formatAgentPublic(updated!);
    },
  );

  r.post(
    "/v1/agents/:id/archive",
    { preHandler: requireAuth, schema: { params: uuidParamSchema } },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const { id } = request.params;
      const row = await deps.db.query.agents.findFirst({
        where: and(eq(agents.id, id), eq(agents.userId, request.userId)),
      });
      if (!row) {
        return sendError(reply, 404, {
          code: "not_found",
          message: "Agent not found",
          retryable: false,
        });
      }
      const archived = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const result = await deps.cursor.archiveAgent(
            apiKey,
            row.cursorAgentId,
          );
          if (!result.ok) {
            throw result.error;
          }
          return result;
        },
      );
      if (!archived.ok) {
        return sendError(reply, 422, {
          code: archived.error.code,
          message: archived.error.message,
          retryable: archived.error.retryable,
        });
      }
      await deps.db
        .update(agents)
        .set({ archivedAt: new Date() })
        .where(eq(agents.id, id));
      await writeAudit(deps.db, {
        userId: request.userId,
        action: "agent_archived",
        payload: { agentId: id },
      });
      return reply.status(204).send();
    },
  );
}

function formatAgentPublic(row: typeof agents.$inferSelect) {
  return {
    id: row.id,
    title: row.title,
    repoUrl: row.repoUrl,
    baseBranch: row.baseBranch,
    defaultModel: row.defaultModel,
    defaultParams: row.defaultParams ?? [],
    defaultMode: row.defaultMode,
    createdAt: row.createdAt.toISOString(),
    archivedAt: row.archivedAt?.toISOString() ?? null,
  };
}
