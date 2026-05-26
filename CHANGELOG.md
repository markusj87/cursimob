# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Password reset flow: `POST /auth/forgot-password`, `POST /auth/reset-password`, `password_reset_tokens` migration, console/capturing mailer stub
- `DELETE /v1/me/cursor-key` — remove encrypted Cursor API key from database
- Usage dashboard pagination: `GET /v1/me/usage?runsPage=&runsPageSize=` with `recentRunsHasMore` metadata
- Worker `run-processor-guards.ts`, integration tests (resume/defer), and CI `test:coverage` thresholds
- API integration tests: concurrent run creation, refresh rotation, password reset E2E
- Mobile: `ChatController` unit tests (send/stop/finalize), usage “load more runs”, remove API key UI
- OpenAPI sync: `DELETE /me`, `DELETE /me/cursor-key`, `POST /auth/forgot-password`, `POST /auth/reset-password`, `POST /agents/{id}/repair`, `GET /me/repos/branches`, `GET /skills`, `thinking` run events, `ask`/`debug` modes, `runInput` on start-run, locales `es`/`fr`/`de`, and `ErrorResponse` component
- OpenAPI drift test comparing Fastify routes with `openapi.yaml`
- Request ID propagation (`X-Request-Id`) and Prometheus `/metrics` in the API
- Worker log redaction via `@cursimob/shared`
- OSS templates: issue forms, PR template, Dependabot, Contributor Covenant
- CI: apply all Drizzle SQL migrations, `pnpm build`, worker coverage job

### Changed

- Expanded README architecture, flows, and onboarding guide
- Mobile chat UX: animations, model settings, run resume, composer improvements, streaming mixin extraction
- Chat module refactors (event applier, stream connector, providers, controller/state extraction)
- Usage token aggregation: normalize SDK field names and fall back to persisted `usage` run events
- Hardened transport, run storage, security, and production deploy readiness
- Shared packages extracted; auth, worker, and mobile streaming hardened

### Fixed

- Mobile: restore `ComposerInteractionMode` import and exhaustive stream switch; `ChatState.copyWith` null clearing for `userPrompt`
- API auth guards for chat and usage routes
- Worker run-processor skip, resume, and defer-without-`cursorRunId` guards (with warn log)
- Redis pub/sub channel documentation and usage totals when `runs.usage` was empty but events existed

### Added (initial)

- Initial monorepo: Flutter mobile app, Fastify API, BullMQ worker
- BYOK Cursor API key storage with envelope encryption
- Cloud agent sessions, streaming runs, WebSocket replay + Redis fan-out
- OpenAPI contract and shared run event schemas
- English and Swedish localization
- CI workflow with lint, tests, CodeQL, gitleaks, and dependency audit
