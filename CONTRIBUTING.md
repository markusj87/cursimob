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
pnpm --filter @cursimob/worker test:coverage
cd apps/mobile && flutter analyze && flutter test
```

Integration tests cover (when `INTEGRATION_TEST=1`):

- Concurrent run creation (`409` when agent is busy)
- Refresh token rotation races
- Password reset flow (forgot → reset → login)
- DB-backed auth and protected routes

## Integration tests (API)

Integration tests live under `apps/api/src/integration/` and run when `INTEGRATION_TEST=1`.

**Local (Docker Postgres + Redis):**

```bash
docker compose -f tooling/docker/compose.yml up -d
cd apps/api && pnpm db:migrate

export INTEGRATION_TEST=1
export DATABASE_URL=postgresql://cursimob:cursimob@localhost:5432/cursimob
export REDIS_URL=redis://localhost:6379
export JWT_SECRET=integration-test-jwt-secret-32-bytes!!
export KEY_ENCRYPTION_KEY=dev-master-key-32-bytes-minimum!
export NODE_ENV=test

pnpm --filter @cursimob/api test
```

On Windows PowerShell, set the same variables with `$env:NAME = "value"` before running the test command.

CI applies every file in `apps/api/drizzle/*.sql` before integration tests — keep new migrations in that folder.

## Pull requests

- Keep vertical slices reviewable.
- Include test plan in PR description.
- Ensure CI is green (lint, typecheck, tests, security scans).

## Cursor SDK

Do not guess SDK behavior. Verify against https://cursor.com/docs/sdk/typescript.md before changing integration code. Flag doc/spec mismatches in PR descriptions.
