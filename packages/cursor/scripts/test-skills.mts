import { eq } from "drizzle-orm";
import { Agent } from "@cursor/sdk";
import { createDb, agents, cursorKeys } from "@cursimob/db";
import { CryptoService } from "@cursimob/shared";

const db = createDb(process.env.DATABASE_URL!);
const crypto = CryptoService.fromEnv(process.env.KEY_ENCRYPTION_KEY!);
const row = await db.query.agents.findFirst({
  where: eq(agents.id, "019e6032-2c22-7473-b209-e2e384703e4a"),
});
const keyRow = await db.query.cursorKeys.findFirst({
  where: eq(cursorKeys.userId, row!.userId),
});
const apiKey = crypto.decrypt(keyRow!);

const created = await Agent.create({
  apiKey,
  name: "skill-test",
  model: { id: "composer-2.5" },
  cloud: {
    repos: [{ url: row!.repoUrl, startingRef: row!.baseBranch }],
    autoCreatePR: true,
  },
});

try {
  const run = await created.send("Summarize this repo in one sentence.", {
    model: { id: "composer-2.5" },
    agents: {
      reviewer: {
        description: "Code reviewer",
        prompt: "You are a concise code reviewer.",
      },
    },
  } as Parameters<typeof created.send>[1]);
  console.log("skill send", (await run.wait()).status);
} catch (error) {
  console.log("skill send failed", error);
}
await created.close();
