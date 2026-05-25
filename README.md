# cursimob

Mobile client for chatting with Cursor cloud coding agents against real repositories.

**Independent open-source project — not affiliated with Cursor or Anysphere.**

Each user brings their own paid Cursor account and API key. The app never ships or proxies a shared key. Agents run in Cursor's cloud VM via the official [`@cursor/sdk`](https://cursor.com/docs/sdk/typescript.md); the phone holds no codebase.

## Architecture

```
Flutter app  ──REST/WS──►  Fastify API  ──BullMQ──►  Worker  ──►  @cursor/sdk
                              │                         │
                              └──── Postgres + Redis ───┘
```

- **apps/mobile** — Flutter UI (Riverpod, go_router, secure token storage)
- **apps/api** — HTTP + WebSocket, auth, encrypted key storage, run orchestration
- **apps/worker** — watches SDK runs, persists events, Redis pub/sub fan-out
- **packages/contracts** — OpenAPI 3.1 + shared event schemas

## Requirements

- Node 20+, pnpm 9+
- Flutter stable
- Docker (Postgres + Redis for local dev)
- A **paid Cursor plan** with a user API key from [Cursor Dashboard → Integrations](https://cursor.com/settings)

## Quick start

```bash
# Infrastructure
docker compose -f tooling/docker/compose.yml up -d

# Apply schema
cd apps/api && pnpm db:migrate

cp .env.example .env   # KEY_ENCRYPTION_KEY must be exactly 32 UTF-8 bytes

pnpm install
pnpm dev:api           # http://localhost:3000/healthz
pnpm dev:worker

cd apps/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Or use `just dev` from the repo root (starts Docker + API + worker in separate windows).

## Production deploy

Production requires non-default `JWT_SECRET` and `KEY_ENCRYPTION_KEY` (exactly 32 UTF-8 bytes). `NODE_ENV=production` fails fast if dev defaults are still set.

```bash
docker compose -f tooling/docker/compose.prod.yml up -d --build
```

Services: API (`3000`), worker health (`3001`), Postgres, Redis. Run migrations against the production database before traffic.

WebSocket auth uses `Sec-WebSocket-Protocol: bearer.<accessToken>` — not query parameters.

## SDK deviations

See plan section 1 in the project docs. Notable points:

- `pull_request`, `usage`, and token `message` events are synthesized from SDK callbacks / terminal state
- `git` metadata is snapshotted per run at completion (Cursor exposes it per-agent)
- Repo listing is GitHub-only and rate-limited via Cursor API

## Security

See [SECURITY.md](SECURITY.md). Cursor keys are encrypted at rest (AES-256-GCM envelope encryption) and never returned to clients after save.

## Legal

Terms and privacy policies for the hosted Service:

- [Terms of Service (EN)](docs/legal/TERMS.en.md) · [SV](docs/legal/TERMS.sv.md)
- [Privacy Policy (EN)](docs/legal/PRIVACY.en.md) · [SV](docs/legal/PRIVACY.sv.md)

Self-hosters are their own data controller — see [docs/legal/SELF_HOSTING.md](docs/legal/SELF_HOSTING.md).

## What we store (hosted Service)

| Data | Purpose | Retention |
|------|---------|-----------|
| Email, password hash, locale, theme | Account & preferences | Until account deletion |
| Encrypted Cursor API key | Run agents on your behalf | Until deletion or key removal |
| Agents, runs, messages, stream events | Chat replay, diffs, usage UI | Run events default **90 days** (see SECURITY.md) |
| Hashed refresh tokens | Session management | Until logout or account deletion |
| Audit log (login, key actions, deletion) | Security | Typically up to **12 months** |

We do **not** sell personal data. Cursor processes prompts and agent output under [Cursor's privacy policy](https://cursor.com/privacy) when you run agents.

Account deletion is available in the mobile app under **Settings → Delete account**.

## License

MIT — see [LICENSE](LICENSE).
