# Security Policy

## Reporting a vulnerability

**Do not open public GitHub issues for security reports.**

Email security reports privately to **security@cursimob.dev**. Include steps to reproduce, impact assessment, and affected versions.

For privacy and legal requests, use the same contact with subject lines **Legal — Privacy** or **Legal — Terms**.

We aim to acknowledge reports within 72 hours.

## Threat model

### Assets

- User Cursor API keys (spend real money on the user's Cursor account)
- App JWT access tokens and refresh tokens
- Run transcripts and persisted events
- User passwords (argon2id hashed)

### Trust boundaries

| Boundary | Trust level |
|----------|-------------|
| Mobile device | Holds app JWT only; never stores raw Cursor key |
| Fastify API + worker | Decrypts Cursor key per request/job; must enforce user scoping |
| Cursor cloud VM | Executes code; agent output treated as untrusted |
| Postgres / Redis | Encrypted keys at rest; refresh tokens stored hashed |

### Mitigations

- AES-256-GCM envelope encryption for Cursor keys; master key from KMS in production
- argon2id passwords; rotating refresh tokens with reuse detection
- Object-level authorization on every endpoint and WebSocket stream
- Structured log redaction (pino + client filter); keys never in URLs or responses
- Rate limits on login, password reset, and key validation
- Password reset tokens stored hashed; forgot-password responses do not reveal account existence
- Append-only audit log for sensitive actions (login, key save/delete, password reset, budget changes, deletion)
- CI: CodeQL, gitleaks, dependency audit

## Data retention

- `run_events`: configurable retention (default 90 days)
- Thinking text and verbose tool payloads: minimized per Cursor Privacy Mode
- See README for what is persisted

## Supported versions

Security fixes apply to the latest release on `main`.
