# Contributing to cursimob

Thank you for contributing. This project targets production-grade quality: small modules, strong typing, and tests that document intent.

## Development setup

1. Clone the repo and follow [README.md](README.md) quick start.
2. Copy `.env.example` to `.env` — never commit secrets.
3. Run `pnpm install` at the repo root.
4. Use Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`.

## Code style

- **TypeScript**: strict mode, no `any`, named exports, files ≤ 500 lines.
- **Dart**: `very_good_analysis`, `dart format`, files ≤ 500 lines.
- Imports at top of file; validate boundaries with zod (TS) / typed models (Dart).
- Public modules get a one-line doc comment describing single responsibility.

## Running checks

```bash
just lint
just typecheck
just test
cd apps/mobile && flutter analyze && flutter test
```

## Pull requests

- Keep vertical slices reviewable.
- Include test plan in PR description.
- Ensure CI is green (lint, typecheck, tests, security scans).

## Cursor SDK

Do not guess SDK behavior. Verify against https://cursor.com/docs/sdk/typescript.md before changing integration code. Flag doc/spec mismatches in PR descriptions.
