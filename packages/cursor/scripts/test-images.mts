import { eq } from "drizzle-orm";
import { Agent } from "@cursor/sdk";
import { createDb, agents, cursorKeys } from "@cursimob/db";
import { CryptoService } from "@cursimob/shared";
import { readFileSync } from "node:fs";

const db = createDb(process.env.DATABASE_URL!);
const crypto = CryptoService.fromEnv(process.env.KEY_ENCRYPTION_KEY!);
const row = await db.query.agents.findFirst({
  where: eq(agents.id, "019e6032-2c22-7473-b209-e2e384703e4a"),
});
const keyRow = await db.query.cursorKeys.findFirst({
  where: eq(cursorKeys.userId, row!.userId),
});
const apiKey = crypto.decrypt(keyRow!);

// 1x1 red PNG
const pngBase64 =
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==";

const created = await Agent.create({
  apiKey,
  name: "image-test",
  model: { id: "composer-2.5" },
  cloud: {
    repos: [{ url: row!.repoUrl, startingRef: row!.baseBranch }],
    autoCreatePR: true,
  },
});

const run = await created.send(
  {
    text: "What color is this pixel? One word only.",
    images: [{ data: pngBase64, mimeType: "image/png" }],
  },
  { model: { id: "composer-2.5" } },
);
console.log("image send status", (await run.wait()).status);
await created.close();
