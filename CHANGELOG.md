# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- OpenAPI sync: `DELETE /me`, `POST /agents/{id}/repair`, `GET /me/repos/branches`, `thinking` run events, `ask`/`debug` modes, `runInput` on start-run, locales `es`/`fr`/`de`, and `ErrorResponse` component
- OpenAPI drift test comparing Fastify routes with `openapi.yaml`
- Request ID propagation (`X-Request-Id`) in the API
- Worker log redaction via `@cursimob/shared`
- OSS templates: issue forms, PR template, Dependabot, Contributor Covenant
- CI: apply all Drizzle SQL migrations and `pnpm build`

### Changed

- Expanded README architecture, flows, and onboarding guide
- Mobile chat UX: animations, model settings, run resume, composer improvements
- Chat module refactors (event applier, stream connector, providers, controller/state extraction)
- Hardened transport, run storage, security, and production deploy readiness
- Shared packages extracted; auth, worker, and mobile streaming hardened

### Fixed

- Mobile: restore `ComposerInteractionMode` import and exhaustive stream switch
- API auth guards for chat and usage routes
- Worker run-processor skip and resume guards

### Added (initial)

- Initial monorepo: Flutter mobile app, Fastify API, BullMQ worker
- BYOK Cursor API key storage with envelope encryption
- Cloud agent sessions, streaming runs, WebSocket replay + Redis fan-out
- OpenAPI contract and shared run event schemas
- English and Swedish localization
- CI workflow with lint, tests, CodeQL, gitleaks, and dependency audit
