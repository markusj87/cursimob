# cursimob

**Mobile client for Cursor cloud coding agents — chat with agents against real Git repositories from your phone.**

> **Independent open-source project — not affiliated with Cursor or Anysphere.**

Each user brings their own **paid Cursor account** and **user API key**. The app never ships or proxies a shared key. Agents execute in Cursor's cloud VM via the official [`@cursor/sdk`](https://cursor.com/docs/sdk/typescript); the phone never holds a codebase checkout.

---

## Table of contents

- [What cursimob does](#what-cursimob-does)
- [Architecture at a glance](#architecture-at-a-glance)
- [End-to-end flows](#end-to-end-flows)
- [Tech stack](#tech-stack)
- [Monorepo layout](#monorepo-layout)
- [Backend (API)](#backend-api)
- [Worker & job queue](#worker--job-queue)
- [Database](#database)
- [Real-time streaming](#real-time-streaming)
- [Flutter mobile app](#flutter-mobile-app)
- [Shared packages](#shared-packages)
- [Getting started](#getting-started)
- [Configuration](#configuration)
- [Development workflow](#development-workflow)
- [Testing & CI](#testing--ci)
- [Production deployment](#production-deployment)
- [Cursor SDK integration notes](#cursor-sdk-integration-notes)
- [Security & privacy](#security--privacy)
- [Contributing](#contributing)
- [License](#license)

---

## What cursimob does

|cursimob handles|Cursor cloud handles|
|---|---|
|User accounts, JWT sessions, encrypted key storage|Agent VM, repo checkout, tool execution|
|Chat UI, run history, model picker, usage dashboard|LLM inference, thinking, file edits, terminal|
|Orchestration, event persistence, WebSocket fan-out|Git operations, PR creation (when applicable)|

**Typical user journey**

1. Register / log in to a cursimob instance (self-hosted or hosted).
2. Paste a **Cursor user API key** (from [Cursor Dashboard → Integrations](https://cursor.com/settings)).
3. Pick a **GitHub repository** and branch; cursimob creates a **cloud agent** bound to that repo.
4. Open a **chat session**, choose model & parameters, send prompts.
5. Watch **live streaming**: thinking, tool calls, assistant text, diffs, plans, PR links.
6. Review **usage** and manage **settings** (locale, theme, API key removal, account deletion).

---

## Architecture at a glance

```
┌─────────────────┐     REST + WebSocket      ┌──────────────────┐
│  Flutter app    │ ◄──────────────────────► │  Fastify API     │
│  (Riverpod)     │   JWT bearer auth         │  (apps/api)      │
└─────────────────┘                           └────────┬─────────┘
                                                       │
                              enqueue run jobs         │ read/write
                                                       ▼
                                              ┌──────────────────┐
                                              │  BullMQ worker   │
                                              │  (apps/worker)   │
                                              └────────┬─────────┘
                                                       │
                                                       │ @cursor/sdk
                                                       ▼
                                              ┌──────────────────┐
                                              │  Cursor Cloud    │
                                              │  (agents + VMs)  │
                                              └──────────────────┘

        Postgres ◄─── durable state (users, agents, runs, events)
        Redis    ◄─── job queue + pub/sub for live stream fan-out
```

### Component responsibilities

| Component | Role |
|-----------|------|
| **apps/mobile** | Flutter UI — auth, sessions, chat, settings, usage |
| **apps/api** | HTTP + WebSocket gateway, auth, encryption, run enqueue, event replay |
| **apps/worker** | Consumes BullMQ jobs, drives `@cursor/sdk`, persists stream events |
| **packages/contracts** | OpenAPI 3.1 spec + Zod schemas for API & run events |
| **packages/cursor** | Typed wrapper around `@cursor/sdk` |
| **packages/db** | Drizzle ORM schema shared by API and worker |
| **packages/shared** | Crypto, event mapping (SDK → wire format), utilities |

---

## End-to-end flows

### Authentication

```mermaid
sequenceDiagram
    participant App as Flutter app
    participant API as Fastify API
    participant DB as Postgres

    App->>API: POST /auth/register or /login
    API->>DB: Store user (argon2id hash)
    API-->>App: accessToken + refreshToken
    Note over App: Tokens in flutter_secure_storage
    App->>API: POST /auth/forgot-password (optional)
    API->>DB: Store hashed reset token, send reset link
    App->>API: POST /auth/reset-password { token, password }
    App->>API: API calls with Authorization: Bearer …
    App->>API: POST /auth/refresh (on 401)
```

- **Access tokens** are short-lived JWTs (default 10 minutes).
- **Refresh tokens** are rotated and stored **hashed** in Postgres.
- **Password reset:** `POST /auth/forgot-password` always returns `202` (no email enumeration). A single-use token is stored hashed and emailed (or logged in dev). `POST /auth/reset-password` sets a new password and revokes refresh tokens.
- The **Cursor API key** is encrypted at rest (AES-256-GCM envelope encryption), **never returned** after save, and can be **removed** with `DELETE /me/cursor-key`.

### Starting a chat run

```mermaid
sequenceDiagram
    participant App as Flutter app
    participant API as Fastify API
    participant Q as BullMQ / Redis
    participant W as Worker
    participant SDK as @cursor/sdk
    participant DB as Postgres

    App->>API: POST /agents/:id/runs { prompt, model, params, mode }
    API->>DB: Insert run (status=queued), user message
    API->>Q: Enqueue start-run job
    API-->>App: { id: runId }
    App->>API: WS /runs/:id/stream?afterSeq=0

    W->>Q: Dequeue job
    W->>DB: Decrypt user's Cursor key
    W->>SDK: agent.send(prompt) + stream deltas
    loop Each SDK event
        W->>DB: Append run_events (seq++)
        W->>Redis: PUBLISH run:{id}
    end
    API->>App: Forward events over WebSocket
    W->>DB: Mark run done/error, store usage
```

**Important invariants**

- Only **one active run** per agent at a time (`queued` | `running` | `cancelling`).
- Runs are **idempotent** via `Idempotency-Key` header on `POST /agents/:id/runs`.
- The worker may **resume** a run if it already has a `cursorRunId` and status is still `running`.
- If a duplicate job sees `running` without a `cursorRunId` yet, it **defers** (logs a warning) instead of calling `startRun` twice.

### Re-opening a chat while a run is in progress

When the user leaves and returns to a chat:

1. The app loads **completed turns** from past runs (`GET /agents/:id/runs` + event replay).
2. It detects an **active run** (`queued` / `running` / `cancelling`).
3. It replays persisted events and **reconnects** to the WebSocket stream from the last sequence number.

This is implemented in `ChatController._resumeActiveRunIfAny()` (`apps/mobile`).

### Event wire format

SDK callbacks are normalized in `packages/shared/src/event-mapper.ts` into a small union consumed by both backend and mobile:

| Event type | Purpose |
|------------|---------|
| `status` | `queued` → `running` → `done` / `error` |
| `message` | Assistant text deltas |
| `thinking` | Thinking text + completion + duration |
| `tool_call` | Tool name, summary, status (`running` / `completed` / `error`) |
| `file_diff` | Parsed from edit/write tool calls |
| `plan` | Plan mode markdown snapshot |
| `pull_request` | PR URL/branch when agent opens a PR |
| `usage` | Token counts at turn end |
| `error` | Structured, retryable errors |

OpenAPI + Zod definitions live in `packages/contracts`.

---

## Tech stack

### Mobile

| Layer | Choice |
|-------|--------|
| Framework | Flutter (stable), Dart 3.11+ |
| State | Riverpod 2 |
| Routing | go_router |
| HTTP | Dio + auth interceptor (auto refresh) |
| WebSocket | web_socket_channel |
| Secure storage | flutter_secure_storage |
| Models | freezed + json_serializable |
| Markdown | flutter_markdown |
| Lint | very_good_analysis |

### Backend

| Layer | Choice |
|-------|--------|
| Runtime | Node 20+, TypeScript (strict), ESM |
| Package manager | pnpm 9 workspaces |
| HTTP | Fastify 5 + fastify-type-provider-zod |
| ORM | Drizzle ORM + PostgreSQL 16 |
| Queue | BullMQ + Redis 7 |
| Auth | JWT access + rotating refresh tokens, argon2id passwords |
| Tests | Vitest |
| Lint | ESLint 9 |

### Infrastructure (local & prod)

| Service | Purpose |
|---------|---------|
| PostgreSQL | Primary datastore |
| Redis | BullMQ backend + run event pub/sub |
| Docker Compose | Local dev (`tooling/docker/compose.yml`) |

---

## Monorepo layout

```
cursimob/
├── apps/
│   ├── mobile/          # Flutter client
│   ├── api/             # Fastify REST + WebSocket server
│   └── worker/          # BullMQ consumer for Cursor runs
├── packages/
│   ├── contracts/       # openapi.yaml, Zod schemas, generated TS types
│   ├── cursor/          # Cursor SDK service wrapper
│   ├── db/              # Drizzle schema (shared)
│   └── shared/          # Crypto, event mapper, queue types
├── tooling/
│   ├── docker/          # compose.yml (dev), compose.prod.yml
│   └── scripts/         # CI helpers (e.g. file-length check)
├── docs/legal/          # Terms, privacy, self-hosting notes
├── .github/workflows/   # CI (TS, Flutter, gitleaks, audit, CodeQL)
├── CONTRIBUTING.md
├── SECURITY.md
└── justfile             # Dev shortcuts (just dev, just mobile, …)
```

---

## Backend (API)

**Entry:** `apps/api/src/index.ts` → `buildApp()` in `app.ts`

### Route modules

| Module | Prefix | Responsibility |
|--------|--------|----------------|
| `health` | `/healthz`, `/readyz`, `/metrics` | Liveness, readiness, Prometheus metrics |
| `auth` | `/v1/auth/*` | Register, login, refresh, logout, forgot/reset password |
| `keys` | `/v1/me/cursor-key` | Save, read status, delete encrypted Cursor key |
| `me` | `/v1/me`, `/v1/me/models` | Profile, account deletion |
| `agents` | `/v1/agents` | CRUD agents, repair, archive |
| `repos` | `/v1/me/repos` | GitHub repo picker and branch list (via Cursor API) |
| `skills` | `/v1/skills` | Composer skill catalog for mobile |
| `chat` | `/v1/agents/:id/runs` | Start run (enqueue worker job) |
| `runs` | `/v1/runs/*`, `/v1/agents/:id/runs` | Run detail, cancel, event replay |
| `stream` | `/v1/runs/:id/stream` | WebSocket live fan-out |
| `usage` | `/v1/me/usage`, `/v1/me/budget` | Token/cost dashboard, budgets, paginated recent runs |

### Cross-cutting concerns

- **Authorization:** every mutating route checks `userId` ownership on agents/runs.
- **Validation:** Zod schemas in `apps/api/src/modules/auth/schema.ts` and `@cursimob/contracts`.
- **Cursor key access:** `CursorService.withUserKey()` decrypts per request/job; keys never logged.
- **Rate limiting:** login, password reset, and key validation endpoints are rate-limited.

Migrations: `apps/api/drizzle/` — apply with `pnpm db:migrate` from `apps/api` (CI and integration tests apply all `*.sql` files in order).

**Usage dashboard query params** (`GET /v1/me/usage`):

| Param | Default | Description |
|-------|---------|-------------|
| `runsPage` | `0` | Zero-based page for recent runs |
| `runsPageSize` | `10` | Runs per page (max 50) |

Totals (`totalTokensIn`, `totalTokensOut`, `runCount`) always cover the full 30-day window. Token counts are read from `runs.usage` with fallback to the latest persisted `usage` run event.

---

## Worker & job queue

**Entry:** `apps/worker/src/index.ts`

The worker subscribes to BullMQ queue `start-run` (configured in `apps/api/src/lib/queue.ts`).

`processRunJob()` (`run-processor.ts`) orchestrates:

1. Load run + agent from Postgres; skip if already terminal (`run-processor-guards.ts`).
2. Resume in-flight runs via Cursor `getRun()` when `cursorRunId` is set.
3. Defer duplicate jobs when status is `running` but `cursorRunId` is not persisted yet.
4. Decrypt user's Cursor API key and call `CursorService.startRun()` (`agent.send()` + `run.stream()`).
5. Map each SDK delta through `mapInteractionUpdate()` → persist to `run_events` → publish on Redis channel `run:{id}`.
6. On `usage` events: normalize token fields and update `runs.usage`.
7. On completion: terminal status, usage summary, optional plan/PR metadata, assistant message row.

**Stale run reconciliation:** `reconcileStaleRuns()` periodically checks long-running DB rows against Cursor `getRun()` status.

---

## Database

Schema source: `packages/db/src/schema.ts` (Drizzle). Applied via `apps/api` migrations.

### Entity relationship (simplified)

```
users ─┬─ cursor_keys (1:1, encrypted)
       ├─ refresh_tokens (1:n)
       ├─ password_reset_tokens (1:n, hashed single-use tokens)
       ├─ agents (1:n) ─ runs (1:n) ─┬─ messages (1:n)
       │                              └─ run_events (1:n, composite PK runId+seq)
       ├─ budgets (optional token ceilings)
       └─ audit_log (append-only)
```

### Core tables

| Table | Description |
|-------|-------------|
| `users` | Email, argon2id password hash, locale, theme, onboarding step |
| `cursor_keys` | Envelope-encrypted Cursor API key + masked suffix |
| `password_reset_tokens` | Hashed single-use password reset tokens |
| `agents` | Maps to Cursor `cursorAgentId`; stores repo URL, branch, default model/params/mode |
| `runs` | One user prompt execution; status machine; optional `cursorRunId`, usage, PR fields |
| `messages` | Persisted user/assistant message bodies per run |
| `run_events` | Ordered event log for replay + WebSocket (`seq` monotonic per run) |
| `budgets` | Optional soft token ceilings per user/agent |
| `audit_log` | Security-sensitive actions (login, key changes, deletion) |

### Run status machine

```
queued → running → done
                 ↘ error
running → cancelling → done (cancelled)
```

Only one row per agent in `queued | running | cancelling` at a time (enforced in `ChatService.startRun`).

---

## Real-time streaming

**WebSocket:** `GET /v1/runs/:id/stream?afterSeq=N`

1. Authenticate via `Authorization: Bearer …` **or** `Sec-WebSocket-Protocol: bearer.<token>` (required in production — tokens must not appear in query strings).
2. Verify run belongs to authenticated user.
3. **Replay** missed events from Postgres (`seq > afterSeq`).
4. **Subscribe** to Redis channel `run:{id}` for live envelopes.
5. Forward JSON frames `{ seq, event }` until run completes or socket closes.

The Flutter client (`WsClient` + `ChatStreamConnector`) parses frames and feeds `ChatController`, which applies events through `applyRunEvent()`.

---

## Flutter mobile app

**Entry:** `apps/mobile/lib/main.dart`

### Architecture pattern

Feature-first folders with a thin **data → domain → presentation** split:

```
lib/
├── app/           # Router (go_router), global providers, theme bootstrap
├── core/          # Dio client, WS client, secure storage, Result type, AppConfig
├── design/        # Theme tokens, shared widgets
├── features/
│   ├── auth/      # Login, register, session
│   ├── keys/      # Cursor API key onboarding and removal
│   ├── sessions/  # Agent list ("chats")
│   ├── chat/      # Main agent chat UI (see below)
│   ├── repo_picker/
│   ├── usage/     # Token dashboard, budgets, paginated recent runs
│   ├── settings/
│   ├── onboarding/
│   └── …
└── l10n/          # EN, SV, DE, ES, FR
```

### Chat feature (most complex screen)

| File | Role |
|------|------|
| `chat_controller.dart` | State machine: send, stream, stop, resume active run, model selection |
| `chat_controller_streaming.dart` | WebSocket streaming, turn finalization, token refresh during stream |
| `chat_state.dart` | Immutable UI state (turns, streaming buffers, errors) |
| `chat_event_applier.dart` | Pure `RunEvent` → state reducer |
| `chat_history_hydrator.dart` | Load completed runs into `ChatTurn` list |
| `chat_active_run.dart` | Detect & resume in-flight runs on screen open |
| `chat_stream_connector.dart` | Parse WebSocket wire frames |
| `chat_message_list.dart` | Message bubbles, thinking panel, scroll-to-bottom |
| `chat_composer.dart` | Input, mode picker, image attachments, skills |
| `model_picker_sheet.dart` | Model + parameter selection (persisted to agent) |

**State management:** `chatControllerProvider` is a `StateNotifierProvider.family` keyed by `agentId` — each chat session gets an isolated controller destroyed when navigating away.

### Navigation flow

```
/ → splash → login/register → onboarding (API key, repo) → /sessions
/sessions → /chat/:agentId
/settings, /usage, /legal/*
```

Redirect logic enforces: authenticated → onboarding complete → main app (`app/router.dart`).

### API base URL

| Environment | Default |
|-------------|---------|
| iOS simulator / desktop | `http://localhost:3000/v1` |
| Android emulator | `http://10.0.2.2:3000/v1` |
| Release builds | **HTTPS/WSS required** — pass `--dart-define=API_BASE_URL=…` |

See `apps/mobile/lib/core/config/app_config.dart`.

### Code generation

After changing freezed/json models:

```bash
cd apps/mobile
dart run build_runner build --delete-conflicting-outputs
```

---

## Shared packages

### `@cursimob/contracts`

- **`openapi.yaml`** — source of truth for REST API; generate TS with `pnpm gen`.
- **`schemas.ts`** — Zod schemas for run events (shared validation).

When changing the API, update OpenAPI first, run `pnpm gen`, then update API routes and mobile Dart models.

### `@cursimob/cursor`

Wraps `@cursor/sdk` operations: create agent, list models/repos, start run, cancel, get run status. Maps SDK errors to app error codes.

### `@cursimob/shared`

- **CryptoService** — AES-256-GCM envelope encryption for Cursor keys.
- **event-mapper** — SDK stream → `RunEvent` union.
- **usage** — normalize Cursor/SDK usage payloads (`inputTokens`, `promptTokens`, etc.).
- **Queue job types** — `StartRunJob` payload for BullMQ.

---

## Getting started

### Prerequisites

| Tool | Version |
|------|---------|
| Node.js | 20+ |
| pnpm | 9+ |
| Flutter | stable channel |
| Docker | For Postgres + Redis |
| Cursor account | Paid plan + user API key |

### 1. Clone & install

```bash
git clone https://github.com/cursimob/cursimob.git
cd cursimob
pnpm install
```

### 2. Environment

```bash
cp .env.example .env
```

**Required:** `KEY_ENCRYPTION_KEY` must be **exactly 32 UTF-8 bytes**. In production also set a strong `JWT_SECRET`.

Users supply their own Cursor key in the app — **never** set `CURSOR_API_KEY` in `.env`.

### 3. Start infrastructure

```bash
docker compose -f tooling/docker/compose.yml up -d
cd apps/api && pnpm db:migrate
```

### 4. Start backend

```bash
pnpm dev:api      # http://localhost:3000/healthz
pnpm dev:worker   # separate terminal
```

Or on Windows: `just dev` (opens API + worker in new terminals).

### 5. Run mobile app

```bash
cd apps/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
# or from repo root:
just mobile
```

### 6. First login

1. Register a cursimob account in the app.
2. Complete onboarding — paste your Cursor user API key.
3. Select a GitHub repository and create an agent session.
4. Send a prompt and watch the stream.

---

## Configuration

Key environment variables (see `.env.example` for full list):

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | PostgreSQL connection string |
| `DATABASE_SSL` | `auto` \| `true` \| `false` |
| `REDIS_URL` | Redis connection string |
| `JWT_SECRET` | Access token signing secret |
| `JWT_ACCESS_TTL_SECONDS` | Access token lifetime (default 600) |
| `JWT_REFRESH_TTL_DAYS` | Refresh token lifetime (default 30) |
| `KEY_ENCRYPTION_KEY` | 32-byte master key for Cursor key encryption |
| `CORS_ORIGINS` | Allowed browser origins |
| `RUN_EVENTS_RETENTION_DAYS` | Event retention policy hint (default 90) |
| `APP_PUBLIC_URL` | Base URL for password-reset links (default `http://localhost:3000`) |
| `PASSWORD_RESET_TTL_MINUTES` | Reset token lifetime in minutes (default 60) |
| `FEATURE_MULTI_REPO` | Multi-repo agents flag |

Mobile release builds:

```bash
flutter run --release \
  --dart-define=API_BASE_URL=https://api.example.com/v1 \
  --dart-define=WS_BASE_URL=wss://api.example.com/v1
```

---

## Development workflow

```bash
just lint          # ESLint across TS packages
just typecheck     # tsc --noEmit
just test          # Vitest (all packages)
pnpm --filter @cursimob/worker test:coverage   # Worker guard coverage thresholds
just gen           # Regenerate OpenAPI TS types

cd apps/mobile && flutter analyze && flutter test
pnpm check:file-length   # Enforce ≤500 lines per source file
```

**Conventions** (see [CONTRIBUTING.md](CONTRIBUTING.md)):

- Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `chore:`
- TypeScript: strict, no `any`, files ≤ 500 lines
- Dart: `dart format`, `very_good_analysis`, files ≤ 500 lines
- Do not guess Cursor SDK behavior — verify against [official SDK docs](https://cursor.com/docs/sdk/typescript)

---

## Testing & CI

GitHub Actions (`.github/workflows/ci.yml`):

| Job | Checks |
|-----|--------|
| `typescript` | lint, typecheck, unit tests, OpenAPI drift, worker coverage, file length |
| `integration` | API tests against real Postgres + Redis (`INTEGRATION_TEST=1`, all Drizzle SQL) |
| `flutter` | `flutter analyze`, `flutter test`, build_runner |
| `gitleaks` | Secret scanning |
| `audit` | `pnpm audit --prod` |
| `codeql` | Static analysis |

---

## Production deployment

Production requires non-default `JWT_SECRET` and `KEY_ENCRYPTION_KEY`. With `NODE_ENV=production`, the API **fails fast** if dev defaults are still configured.

```bash
docker compose -f tooling/docker/compose.prod.yml up -d --build
```

Services: API (`3000`), worker health (`3001`), Postgres, Redis.

**Before traffic:** run database migrations against the production database.

**WebSocket auth:** use `Sec-WebSocket-Protocol: bearer.<accessToken>` — not query parameters.

Self-hosters act as their own data controller — see [docs/legal/SELF_HOSTING.md](docs/legal/SELF_HOSTING.md).

---

## Operations runbook

Short notes for operators self-hosting the API and worker.

### Stale runs

The worker runs `reconcileStaleRuns()` on startup and every **5 minutes**. It compares long-running Postgres rows (`queued`, `running`, `cancelling`) against Cursor `getRun()` status and finalizes rows that are terminal in Cursor but still open locally.

If users report a stuck run:

1. Confirm the worker process is healthy (`GET :3001/healthz` and `:3001/readyz`).
2. Check worker logs for reconciliation errors.
3. Inspect the run row in Postgres (`runs.status`, `cursor_run_id`, `finished_at`).
4. Restart the worker to trigger an immediate reconciliation pass.
5. If still stuck, cancel from the app or `POST /v1/runs/{id}/cancel` and verify the worker picks up the cancel signal.

### Event retention purge

The worker purges old `run_events` rows daily using `RUN_EVENTS_RETENTION_DAYS` (default **90**). Lower the env var to retain less history; raise it for longer replay windows (more storage).

If purge jobs fail, check worker logs for `Run event retention purge failed`. Purge is best-effort and does not delete run summary rows in `runs` — only append-only event payloads.

---

## Cursor SDK integration notes

cursimob adapts the SDK to a mobile-friendly event stream. Notable synthesized or mapped behaviors:

| Wire event | Source |
|------------|--------|
| `pull_request`, `usage` | Built from terminal `run.wait()` result and `turn-ended` deltas (field names normalized) |
| `file_diff` | Parsed from edit/write/search_replace tool calls |
| `plan` | Plan-mode text buffer at run end |
| `status` | SDK status messages + terminal state |

**Git metadata** is snapshotted per run at completion (Cursor exposes branch/PR info per agent session).

**Repo listing** is GitHub-only, rate-limited via Cursor API.

Always verify SDK changes against https://cursor.com/docs/sdk/typescript before modifying `packages/cursor` or `packages/shared/src/event-mapper.ts`.

---

## Security & privacy

See [SECURITY.md](SECURITY.md) for the full threat model and reporting process.

**Summary**

- Cursor API keys: AES-256-GCM envelope encryption at rest; never returned after save; decrypted only in API/worker memory per job.
- Passwords: argon2id.
- Sessions: short JWT + rotating hashed refresh tokens; refresh tokens revoked on password reset.
- Password reset tokens stored hashed; responses do not reveal whether an email exists.
- Authorization: object-level checks on every REST route and WebSocket stream.
- Logging: structured redaction (no keys, passwords, or tokens in logs).
- CI: gitleaks, dependency audit, CodeQL.

### What the hosted service stores

| Data | Purpose | Typical retention |
|------|---------|-------------------|
| Email, password hash, locale, theme | Account & preferences | Until account deletion |
| Encrypted Cursor API key | Run agents on your behalf | Until deletion or key removal in Settings |
| Agents, runs, messages, stream events | Chat replay, diffs, usage UI | Run events default **90 days** |
| Hashed refresh tokens | Session management | Until logout or deletion |
| Audit log | Security | Up to **12 months** |

We do **not** sell personal data. Cursor processes prompts and agent output under [Cursor's privacy policy](https://cursor.com/privacy) when you run agents.

Account deletion: **Settings → Delete account** in the mobile app.

Legal documents: [Terms (EN)](docs/legal/TERMS.en.md) · [Privacy (EN)](docs/legal/PRIVACY.en.md) · [Self-hosting](docs/legal/SELF_HOSTING.md)

---

## Contributing

We welcome forks and PRs. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting changes.

1. Fork the repo and create a feature branch.
2. Follow the dev setup above.
3. Keep PRs as vertical slices with tests.
4. Ensure CI passes.

---

## License

MIT — see [LICENSE](LICENSE).
