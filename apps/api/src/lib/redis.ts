import type { FastifyBaseLogger } from "fastify";
import { Redis, type RedisOptions } from "ioredis";

const BASE_OPTIONS: RedisOptions = {
  maxRetriesPerRequest: null,
  enableReadyCheck: true,
};

function attachErrorLogger(client: Redis, logger?: FastifyBaseLogger): Redis {
  client.on("error", (err: Error) => {
    logger?.warn({ err: err.message }, "Redis connection error");
  });
  return client;
}

/** Redis client that logs connection errors instead of crashing the process. */
export function createRedisClient(
  url: string,
  logger?: FastifyBaseLogger,
): Redis {
  return attachErrorLogger(new Redis(url, BASE_OPTIONS), logger);
}

/** Duplicate subscriber with the same non-fatal error handling. */
export function createRedisSubscriber(
  client: Redis,
  logger?: FastifyBaseLogger,
): Redis {
  return attachErrorLogger(client.duplicate(), logger);
}

/** Closes a Redis subscriber without throwing on already-closed connections. */
export async function closeRedisSubscriber(
  subscriber: Redis,
  channel?: string,
): Promise<void> {
  try {
    if (channel) {
      await subscriber.unsubscribe(channel);
    }
  } catch {
    // Ignore cleanup races when the socket is already gone.
  }
  try {
    if (subscriber.status !== "end") {
      await subscriber.quit();
    }
  } catch {
    try {
      subscriber.disconnect();
    } catch {
      // Ignore secondary cleanup failures.
    }
  }
}

/** Closes a Redis client without crashing on already-closed connections. */
export async function closeRedisClient(client: Redis): Promise<void> {
  try {
    if (client.status !== "end") {
      await client.quit();
    }
  } catch {
    try {
      client.disconnect();
    } catch {
      // Ignore secondary cleanup failures.
    }
  }
}
