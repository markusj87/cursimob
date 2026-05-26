import type { FastifyInstance } from "fastify";
import { COMPOSER_SKILLS } from "@cursimob/shared";
import { requireAuth } from "../../lib/auth-middleware.js";

/** Composer skill catalog for mobile clients. */
export async function registerSkillsRoutes(
  app: FastifyInstance,
): Promise<void> {
  app.get(
    "/v1/skills",
    { preHandler: requireAuth },
    async () => ({
      items: COMPOSER_SKILLS.map((skill) => ({
        id: skill.id,
        title: skill.title,
        description: skill.description,
        prompt: skill.prompt,
      })),
    }),
  );
}
