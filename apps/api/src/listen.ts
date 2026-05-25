import type { FastifyInstance } from "fastify";
import { loadConfig } from "./config.js";

const RETRY_MS = 400;
const MAX_ATTEMPTS = 15;

function isAddrInUse(error: unknown): boolean {
  return (
    typeof error === "object" &&
    error !== null &&
    "code" in error &&
    (error as NodeJS.ErrnoException).code === "EADDRINUSE"
  );
}

/** Waits for tsx watch to release the listen port after a hot reload. */
export async function listenWithRetry(app: FastifyInstance): Promise<void> {
  const config = loadConfig();
  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      await app.listen({ port: config.PORT, host: config.HOST });
      return;
    } catch (error) {
      if (!isAddrInUse(error) || attempt === MAX_ATTEMPTS) {
        throw error;
      }
      app.log.warn(
        { port: config.PORT, attempt, maxAttempts: MAX_ATTEMPTS },
        "Port busy after reload, retrying",
      );
      await new Promise((resolve) => setTimeout(resolve, RETRY_MS * attempt));
    }
  }
}
