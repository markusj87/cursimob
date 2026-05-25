import type { FastifyInstance, FastifyRequest } from "fastify";
import type { AppDeps } from "../../app.js";
import { and, eq, gt } from "drizzle-orm";
import { runEvents, runs } from "../../db/schema.js";
import { runEventEnvelopeSchema } from "@cursimob/contracts";
import { extractBearerToken, verifyAccessToken } from "../../lib/jwt.js";
import { createRedisSubscriber, closeRedisSubscriber } from "../../lib/redis.js";
import { afterSeqQuerySchema, uuidParamSchema } from "../../lib/route-params.js";

/** WebSocket streaming with Postgres replay and Redis live fan-out. */
export async function registerStreamRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  app.get(
    "/v1/runs/:id/stream",
    { websocket: true },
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
    const params = uuidParamSchema.safeParse(request.params);
    if (!params.success) {
      socket.send(JSON.stringify({ error: "validation_error" }));
      socket.close();
      return;
    }
    const query = afterSeqQuerySchema.safeParse(request.query);
    if (!query.success) {
      socket.send(JSON.stringify({ error: "validation_error" }));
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
    const runId = params.data.id;
    const afterSeq = query.data.afterSeq ?? 0;
    const run = await deps.db.query.runs.findFirst({
      where: and(eq(runs.id, runId), eq(runs.userId, decoded.sub)),
    });
    if (!run) {
      socket.send(JSON.stringify({ error: "forbidden" }));
      socket.close();
      return;
    }

    const backlog = await deps.db.query.runEvents.findMany({
      where: and(eq(runEvents.runId, runId), gt(runEvents.seq, afterSeq)),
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
    const channel = deps.publisher.channel(runId);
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
