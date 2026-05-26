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

for (const mode of ["agent", "plan", "ask", "debug"] as const) {
  try {
    const created = await Agent.create({
      apiKey,
      name: `mode-test-${mode}`,
      model: { id: "composer-2.5" },
      cloud: {
        repos: [{ url: row!.repoUrl, startingRef: row!.baseBranch }],
        autoCreatePR: true,
      },
      mode,
    } as Parameters<typeof Agent.create>[0]);
    const run = await created.send("Reply with only the word ok.", {
      model: { id: "composer-2.5" },
      mode,
    } as Parameters<typeof created.send>[1]);
    const result = await run.wait();
    console.log(mode, "OK", result.status);
    await created.close();
  } catch (error) {
    const err = error as { code?: string; message?: string };
    console.log(mode, "FAIL", err.code ?? err.message);
  }
}
