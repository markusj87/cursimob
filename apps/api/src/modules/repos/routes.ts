import type { FastifyInstance } from "fastify";
import type { AppDeps } from "../../app.js";
import { requireAuth, sendError } from "../../lib/auth-middleware.js";
import { listGitHubBranches, parseGitHubRepoUrl } from "../../lib/github-branches.js";

const REPOS_CACHE_TTL = 60;
const BRANCHES_CACHE_TTL = 300;

/** Lists connected GitHub repositories via Cursor SDK. */
export async function registerReposRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  app.get(
    "/v1/me/repos",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const cacheKey = `repos:${request.userId}`;
      const cached = await deps.redis.get(cacheKey);
      if (cached) {
        return JSON.parse(cached) as { connected: boolean; items: unknown[] };
      }
      const result = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const repos = await deps.cursor.listRepositories(apiKey);
          if (!repos.ok) {
            throw repos.error;
          }
          return repos.value;
        },
      );
      if (!result.ok) {
        return sendError(reply, 400, {
          code: result.error.code,
          message: result.error.message,
          retryable: result.error.retryable,
          details: result.error.details,
        });
      }
      const payload = {
        connected: result.value.length > 0,
        items: result.value,
      };
      await deps.redis.setex(cacheKey, REPOS_CACHE_TTL, JSON.stringify(payload));
      return payload;
    },
  );

  app.post(
    "/v1/me/repos/check",
    { preHandler: requireAuth },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      await deps.redis.del(`repos:${request.userId}`);
      const result = await deps.cursor.withUserKey(
        deps.db,
        request.userId,
        async (apiKey) => {
          const repos = await deps.cursor.listRepositories(apiKey);
          if (!repos.ok) {
            throw repos.error;
          }
          return repos.value;
        },
      );
      if (!result.ok) {
        if (result.error.code === "integration_not_connected") {
          return {
            connected: false,
            provider: result.error.details?.["provider"] as string | undefined,
            helpUrl: result.error.details?.["helpUrl"] as string | undefined,
          };
        }
        return sendError(reply, 400, {
          code: result.error.code,
          message: result.error.message,
          retryable: result.error.retryable,
        });
      }
      return { connected: result.value.length > 0 };
    },
  );

  app.get(
    "/v1/me/repos/branches",
    {
      preHandler: requireAuth,
      config: { rateLimit: { max: 10, timeWindow: "1 minute" } },
    },
    async (request, reply) => {
      if (!request.userId) {
        return;
      }
      const url = (request.query as { url?: string }).url?.trim();
      if (!url) {
        return sendError(reply, 400, {
          code: "validation_error",
          message: "Query parameter url is required",
          retryable: false,
        });
      }
      if (!parseGitHubRepoUrl(url)) {
        return sendError(reply, 400, {
          code: "validation_error",
          message: "Only github.com repository URLs are supported",
          retryable: false,
        });
      }

      const cacheKey = `branches:v2:${request.userId}:${url}`;
      const cached = await deps.redis.get(cacheKey);
      if (cached) {
        return JSON.parse(cached) as {
          items: string[];
          defaultBranch: string | null;
          manualEntry: boolean;
        };
      }

      const branches = await listGitHubBranches(url);
      await deps.redis.setex(
        cacheKey,
        BRANCHES_CACHE_TTL,
        JSON.stringify(branches),
      );
      return branches;
    },
  );
}
