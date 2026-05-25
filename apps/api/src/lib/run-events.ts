import type { Redis as RedisClient } from "ioredis";

/** Publishes run events to Redis pub/sub for cross-instance fan-out. */
export class RunEventPublisher {
  constructor(private readonly redis: RedisClient) {}

  channel(runId: string): string {
    return `run:${runId}`;
  }

  async publish(
    runId: string,
    payload: Record<string, unknown>,
  ): Promise<void> {
    await this.redis.publish(this.channel(runId), JSON.stringify(payload));
  }
}
