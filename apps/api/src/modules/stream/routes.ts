import type { FastifyInstance, FastifyRequest } from "fastify";
import { sql } from "drizzle-orm";
import jwt from "jsonwebtoken";
import type { AppDeps } from "../../app.js";
import type { JwtPayload } from "../../lib/auth-middleware.js";
import { and, eq, gt } from "drizzle-orm";
import { runEvents, runs } from "../../db/schema.js";
import { runEventEnvelopeSchema } from "@cursimob/contracts";

/** WebSocket streaming with Postgres replay and Redis live fan-out. */
export async function registerStreamRoutes(
  app: FastifyInstance,
  deps: AppDeps,
): Promise<void> {
  app.get(
    "/v1/runs/:id/stream",
    { websocket: true },
    (socket, request: FastifyRequest<{ Params: { id: string }; Querystring: { afterSeq?: string; token?: string } }>) => {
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
    Querystring: { afterSeq?: string; token?: string };
  }>,
  deps: AppDeps,
): Promise<void> {
  try {
    const rawToken =
      request.headers.authorization?.replace(/^Bearer\s+/i, "") ??
      request.query.token;
    if (!rawToken) {
      socket.send(JSON.stringify({ error: "unauthorized" }));
      socket.close();
      return;
    }
    const decoded = jwt.verify(
      rawToken,
      deps.config.JWT_SECRET,
    ) as JwtPayload;
    const runId = request.params.id;
    const afterSeq = Number(request.query.afterSeq ?? 0);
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

    const subscriber = deps.redis.duplicate();
    const channel = deps.publisher.channel(runId);
    await subscriber.subscribe(channel);
    subscriber.on("message", (_ch: string, message: string) => {
      socket.send(message);
    });

    socket.on("close", () => {
      void subscriber.unsubscribe(channel);
      subscriber.disconnect();
    });
  } catch {
    socket.close();
  }
}
