import type { FastifyInstance, FastifyRequest } from "fastify";
import type { AppDeps } from "../../app.js";
import { and, eq, gt } from "drizzle-orm";
import { runEvents, runs } from "../../db/schema.js";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import { extractBearerToken, verifyAccessToken } from "../../lib/jwt.js";
import { createRedisSubscriber, closeRedisSubscriber } from "../../lib/redis.js";
import {
  authorizeStreamRun,
  parseStreamRequest,
} from "./validate.js";

/** WebSocket streaming with Postgres replay and Redis live fan-out. */
export async function registerStreamRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  app.get(
    "/v1/runs/:id/stream",
    {
      websocket: true,
      config: { rateLimit: { max: 60, timeWindow: "1 minute" } },
    },
    (
      socket,
      request: FastifyRequest<{
        Params: { id: string };
        Querystring: { afterSeq?: string };
      }>,
    ) => {
      void handleStream(socket, request, deps);
    },
  );
}

async function handleStream(
  socket: {
    send: (data: string) => void;
    close: () => void;
    on: (event: string, cb: () => void) => void;
  },
  request: FastifyRequest<{
    Params: { id: string };
    Querystring: { afterSeq?: string };
  }>,
  deps: AppDeps,
): Promise<void> {
  try {
    const parsed = parseStreamRequest(request.params, request.query);
    if (typeof parsed === "string") {
      socket.send(JSON.stringify({ error: parsed }));
      socket.close();
      return;
    }

    const protocolHeader = request.headers["sec-websocket-protocol"];
    const rawToken = extractBearerToken(
      request.headers.authorization,
      typeof protocolHeader === "string" ? protocolHeader : undefined,
    );
    if (!rawToken) {
      socket.send(JSON.stringify({ error: "unauthorized" }));
      socket.close();
      return;
    }

    const decoded = verifyAccessToken(rawToken, deps.config.JWT_SECRET);
    const run = await deps.db.query.runs.findFirst({
      where: eq(runs.id, parsed.runId),
    });
    const ownershipError = authorizeStreamRun(decoded.sub, run);
    if (ownershipError) {
      socket.send(JSON.stringify({ error: ownershipError }));
      socket.close();
      return;
    }

    const backlog = await deps.db.query.runEvents.findMany({
      where: and(
        eq(runEvents.runId, parsed.runId),
        gt(runEvents.seq, parsed.afterSeq),
      ),
      orderBy: [runEvents.seq],
    });
    for (const item of backlog) {
      const envelope = runEventEnvelopeSchema.parse({
        seq: item.seq,
        event: item.payload,
      });
      socket.send(JSON.stringify(envelope));
    }

    const subscriber = createRedisSubscriber(deps.redis, request.log);
    const channel = deps.publisher.channel(parsed.runId);
    await subscriber.subscribe(channel);
    subscriber.on("message", (_ch: string, message: string) => {
      try {
        runEventEnvelopeSchema.parse(JSON.parse(message));
        socket.send(message);
      } catch {
        // Ignore malformed live frames.
      }
    });

    socket.on("close", () => {
      void closeRedisSubscriber(subscriber, channel);
    });
  } catch {
    socket.close();
  }
}
