import { buildApp } from "./app.js";
import { listenWithRetry } from "./listen.js";

function isRedisConnectionClosed(error: unknown): boolean {
  return (
    error instanceof Error &&
    error.message.includes("Connection is closed")
  );
}

async function main(): Promise<void> {
  process.on("uncaughtException", (error) => {
    if (isRedisConnectionClosed(error)) {
      console.warn("Ignored Redis cleanup error:", error.message);
      return;
    }
    console.error(error);
    process.exit(1);
  });

  const app = await buildApp();
  await listenWithRetry(app);

  const shutdown = async (signal: string) => {
    app.log.info(`Shutting down API (${signal})`);
    await app.close();
    process.exit(0);
  };
  process.on("SIGTERM", () => void shutdown("SIGTERM"));
  process.on("SIGINT", () => void shutdown("SIGINT"));
}

main().catch((err: unknown) => {
  console.error(err);
  process.exit(1);
});
