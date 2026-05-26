export interface ComposerSkillDefinition {
  id: string;
  title: string;
  description: string;
  prompt: string;
}

/** Built-in composer skills served by GET /v1/skills. */
export const COMPOSER_SKILLS: ComposerSkillDefinition[] = [
  {
    id: "code-reviewer",
    title: "Code reviewer",
    description: "Review changes for bugs, style, and maintainability.",
    prompt:
      "You are a thorough code reviewer. Focus on correctness, edge cases, and clear suggestions.",
  },
  {
    id: "security-audit",
    title: "Security audit",
    description: "Look for vulnerabilities and unsafe patterns.",
    prompt:
      "You are a security engineer. Prioritize exploitable risks and concrete fixes.",
  },
  {
    id: "write-tests",
    title: "Write tests",
    description: "Add focused tests for the touched behavior.",
    prompt:
      "You are a test author. Prefer minimal, high-signal tests that cover real behavior.",
  },
  {
    id: "explain-code",
    title: "Explain code",
    description: "Explain how the code works in plain language.",
    prompt:
      "You are a patient teacher. Explain architecture and data flow without changing code unless asked.",
  },
];
