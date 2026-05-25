# Code Quality Refactor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bring the codebase back in line with `CONTRIBUTING.md` (files ≤ 500 lines, single responsibility, reviewable slices) without changing user-visible behavior.

**Architecture:** Split the largest “god files” first (mobile chat, theme), then harden tooling (lint + file-size guard), then add targeted tests around untested critical paths (worker run lifecycle, API routes). Each phase ships independently and keeps CI green.

**Tech Stack:** Flutter/Riverpod, Fastify/zod, Vitest, ESLint flat config, GitHub Actions CI, `just` tasks.

---

## Current violations (baseline)

| File | Lines | Issue |
|------|------:|-------|
| `apps/mobile/lib/features/chat/presentation/chat_screen.dart` | 902 | Controller + state + UI + provider in one file |
| `apps/mobile/lib/design/theme.dart` | 533 | Theme builder + extension in one file |
| `apps/worker/src/run-processor.ts` | 412 | Approaching limit; no tests |
| 8 other Dart screens | 300–461 | Trending toward limit |

Backend TS is already compliant (max hand-written file ~412 lines).

---

## Target file layout

### Phase 1 — Chat feature split

```
apps/mobile/lib/features/chat/
├── domain/
│   └── chat_turn.dart              # ChatTurn (~20 lines)
├── presentation/
│   ├── chat_state.dart             # ChatState + copyWith (~150 lines)
│   ├── chat_controller.dart        # ChatController (~540 lines → next split candidate)
│   ├── chat_providers.dart         # chatControllerProvider (~15 lines)
│   ├── chat_screen.dart            # ChatScreen + _ChatInlineBanner (~220 lines)
│   ├── chat_inline_banner.dart     # optional: extract banner (~40 lines)
│   └── ... (existing widgets)
```

**Note:** `ChatController` will still exceed 500 lines after the first split. Phase 1b (optional follow-up in same PR or next) extracts streaming into `chat_stream_connector.dart`.

### Phase 2 — Theme split

```
apps/mobile/lib/design/
├── theme.dart                      # AppTheme.dark/light + _build (~280 lines)
└── theme_extension.dart            # AppThemeExtension (~250 lines)
```

### Phase 3 — Lint parity

```
packages/shared/eslint.config.js    # copy pattern from apps/api
apps/worker/eslint.config.js
.github/workflows/ci.yml            # lint all TS packages
```

### Phase 4 — Tests

```
apps/worker/src/run-processor.test.ts
apps/api/src/modules/chat/routes.test.ts   # or integration slice
tooling/scripts/check-file-length.mjs        # optional CI guard
```

---

## Phase 1: Split `chat_screen.dart`

**Risk:** Low if imports are updated carefully. Existing widget tests import `chat_screen.dart` for `ChatState` / `ChatTurn` — update imports in tests after each move.

**Verification after every task:**

```bash
cd apps/mobile
dart format lib/features/chat test
flutter analyze
flutter test
```

---

### Task 1: Extract `ChatTurn` to domain

**Files:**
- Create: `apps/mobile/lib/features/chat/domain/chat_turn.dart`
- Modify: `apps/mobile/lib/features/chat/presentation/chat_screen.dart`
- Modify: `apps/mobile/lib/features/chat/presentation/chat_message_list.dart` (imports `ChatTurn` from chat_screen today)
- Modify: `apps/mobile/test/chat_stream_test.dart` (if needed)

- [ ] **Step 1: Create `chat_turn.dart`**

```dart
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';

/// One completed user prompt + agent activity/response in chat history.
class ChatTurn {
  const ChatTurn({
    required this.userPrompt,
    this.assistantText = '',
    this.toolCalls = const [],
    this.thinkingText = '',
    this.thinkingDurationMs,
  });

  final String userPrompt;
  final String assistantText;
  final List<ChatToolCall> toolCalls;
  final String thinkingText;
  final int? thinkingDurationMs;

  bool get hasActivity => thinkingText.isNotEmpty || toolCalls.isNotEmpty;
}
```

- [ ] **Step 2: Remove `ChatTurn` from `chat_screen.dart`; add import**

```dart
import 'package:cursimob/features/chat/domain/chat_turn.dart';
```

- [ ] **Step 3: Update `chat_message_list.dart` import**

Replace:
```dart
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
```
With:
```dart
import 'package:cursimob/features/chat/domain/chat_turn.dart';
```

- [ ] **Step 4: Run verification**

```bash
cd apps/mobile && flutter analyze && flutter test
```

Expected: all tests pass; no analyzer errors.

- [ ] **Step 5: Commit**

```bash
git add apps/mobile/lib/features/chat/domain/chat_turn.dart \
        apps/mobile/lib/features/chat/presentation/chat_screen.dart \
        apps/mobile/lib/features/chat/presentation/chat_message_list.dart
git commit -m "refactor(mobile): extract ChatTurn to domain"
```

---

### Task 2: Extract `ChatState` to `chat_state.dart`

**Files:**
- Create: `apps/mobile/lib/features/chat/presentation/chat_state.dart`
- Modify: `apps/mobile/lib/features/chat/presentation/chat_screen.dart`
- Modify: `apps/mobile/test/chat_stream_test.dart`

- [ ] **Step 1: Create `chat_state.dart`**

Move `const _unset = Object();`, `class ChatState { ... }`, and required imports:

```dart
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_tool_call.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';

const chatStateUnset = Object();

/// Riverpod state for an active agent chat session.
class ChatState {
  // ... move entire class unchanged ...
  // Rename _unset references to chatStateUnset (or keep private const in same file)
}
```

Keep `_unset` as a private top-level in `chat_state.dart` (same file scope as today).

- [ ] **Step 2: Update `chat_screen.dart`**

Add:
```dart
import 'package:cursimob/features/chat/presentation/chat_state.dart';
```
Remove moved code.

- [ ] **Step 3: Update tests**

In `test/chat_stream_test.dart`, change:
```dart
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
```
To:
```dart
import 'package:cursimob/features/chat/presentation/chat_state.dart';
```

- [ ] **Step 4: Run verification**

```bash
cd apps/mobile && flutter analyze && flutter test
```

- [ ] **Step 5: Commit**

```bash
git commit -m "refactor(mobile): extract ChatState from chat screen"
```

---

### Task 3: Extract `ChatController` to `chat_controller.dart`

**Files:**
- Create: `apps/mobile/lib/features/chat/presentation/chat_controller.dart`
- Modify: `apps/mobile/lib/features/chat/presentation/chat_screen.dart`

- [ ] **Step 1: Create `chat_controller.dart`**

Move entire `class ChatController extends StateNotifier<ChatState> { ... }` with its imports. Required imports:

```dart
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/core/websocket/ws_client.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/domain/chat_run_content.dart';
import 'package:cursimob/features/chat/domain/chat_turn.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
```

Add one-line doc comment on the class.

- [ ] **Step 2: Slim `chat_screen.dart`**

Keep only UI + `_modelForId` helper (or move helper to `chat_controller.dart` / small util).

- [ ] **Step 3: Run verification**

```bash
cd apps/mobile && flutter analyze && flutter test
```

- [ ] **Step 4: Commit**

```bash
git commit -m "refactor(mobile): extract ChatController from chat screen"
```

---

### Task 4: Extract Riverpod provider + inline banner

**Files:**
- Create: `apps/mobile/lib/features/chat/presentation/chat_providers.dart`
- Create: `apps/mobile/lib/features/chat/presentation/chat_inline_banner.dart` (optional but recommended)
- Modify: `apps/mobile/lib/features/chat/presentation/chat_screen.dart`
- Modify: `apps/mobile/lib/app/router.dart` or wherever `ChatScreen` is routed (imports unchanged if route only references `ChatScreen`)

- [ ] **Step 1: Create `chat_providers.dart`**

```dart
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/features/chat/presentation/chat_controller.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatControllerProvider =
    StateNotifierProvider.family<ChatController, ChatState, String>(
  (ref, agentId) {
    return ChatController(
      agentId: agentId,
      chatRepo: ref.watch(chatRepositoryProvider),
      agentsRepo: ref.watch(agentsRepositoryProvider),
      authRepo: ref.watch(authRepositoryProvider),
      tokenStorage: ref.watch(tokenStorageProvider),
    );
  },
);
```

- [ ] **Step 2: Extract `_ChatInlineBanner` to public `ChatInlineBanner`**

Move widget to `chat_inline_banner.dart`; rename to `ChatInlineBanner`.

- [ ] **Step 3: Final `chat_screen.dart` should be ~200 lines**

Imports:
```dart
import 'package:cursimob/features/chat/presentation/chat_providers.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/chat/presentation/chat_inline_banner.dart';
```

- [ ] **Step 4: Run verification + line count**

```bash
cd apps/mobile
flutter analyze && flutter test
Get-Content lib/features/chat/presentation/chat_screen.dart | Measure-Object -Line
```

Expected: `chat_screen.dart` ≤ 250 lines; `chat_controller.dart` ~540 lines (flagged for Task 5).

- [ ] **Step 5: Commit**

```bash
git commit -m "refactor(mobile): extract chat providers and inline banner"
```

---

### Task 5 (Phase 1b): Split streaming out of `ChatController`

**Goal:** Get `chat_controller.dart` ≤ 500 lines by extracting WS replay/live loop.

**Files:**
- Create: `apps/mobile/lib/features/chat/presentation/chat_stream_connector.dart`
- Modify: `apps/mobile/lib/features/chat/presentation/chat_controller.dart`

- [ ] **Step 1: Write failing unit-style test for stream frame handling**

Create `apps/mobile/test/chat_stream_connector_test.dart`:

```dart
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_stream_connector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseFrame returns seq event when frame has seq', () {
    final parsed = ChatStreamConnector.parseFrame({
      'seq': 3,
      'event': {'type': 'status', 'state': 'running', 'mode': 'agent'},
    });
    expect(parsed.seq, 3);
    expect(parsed.event, isA<RunEvent>());
  });
}
```

- [ ] **Step 2: Run test — expect FAIL**

```bash
cd apps/mobile && flutter test test/chat_stream_connector_test.dart
```

- [ ] **Step 3: Implement `ChatStreamConnector`**

Extract from controller:
- `_connectStream` loop body
- `_handleFrame`
- `_ensureAccessToken` (or keep in controller if shared)

Expose:
```dart
class ChatStreamConnector {
  const ChatStreamConnector();

  static ParsedFrame parseFrame(Map<String, dynamic> frame) { ... }

  Stream<StreamFrameResult> connect({ ... }) { ... }
}
```

Controller delegates to connector; controller keeps `_applyEvent` and state mutations.

- [ ] **Step 4: Run all mobile tests**

```bash
cd apps/mobile && flutter test
```

- [ ] **Step 5: Verify line counts**

Both `chat_controller.dart` and `chat_stream_connector.dart` should be ≤ 500 lines.

- [ ] **Step 6: Commit**

```bash
git commit -m "refactor(mobile): extract chat stream connector"
```

---

## Phase 2: Split `theme.dart`

### Task 6: Extract `AppThemeExtension`

**Files:**
- Create: `apps/mobile/lib/design/theme_extension.dart`
- Modify: `apps/mobile/lib/design/theme.dart`
- Modify: any files importing extension only (likely none — all use `theme.dart`)

- [ ] **Step 1: Move `AppThemeExtension` class to `theme_extension.dart`**

- [ ] **Step 2: Export from `theme.dart` for stable imports**

At bottom of `theme.dart`:
```dart
export 'theme_extension.dart';
```

Or update direct imports if any file imports extension separately.

- [ ] **Step 3: Verify**

```bash
cd apps/mobile && flutter analyze && flutter test
```

Expected: both files ≤ 300 lines each.

- [ ] **Step 4: Commit**

```bash
git commit -m "refactor(mobile): split AppThemeExtension from theme.dart"
```

---

## Phase 3: Lint parity across monorepo

### Task 7: Add ESLint to `packages/shared` and `apps/worker`

**Files:**
- Create: `packages/shared/eslint.config.js`
- Create: `apps/worker/eslint.config.js`
- Modify: `packages/shared/package.json` (ensure `"lint": "eslint src"` exists)
- Modify: `apps/worker/package.json` (ensure `"lint": "eslint src"` exists)
- Modify: `.github/workflows/ci.yml`

- [ ] **Step 1: Copy config from API**

`packages/shared/eslint.config.js`:
```javascript
import eslint from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  eslint.configs.recommended,
  ...tseslint.configs.recommended,
  { ignores: ["dist/**"] },
  {
    rules: {
      "@typescript-eslint/no-unused-vars": [
        "error",
        { argsIgnorePattern: "^_", varsIgnorePattern: "^_" },
      ],
    },
  },
);
```

Duplicate for `apps/worker/eslint.config.js`.

- [ ] **Step 2: Add devDependencies if missing**

In each package.json:
```json
"devDependencies": {
  "eslint": "^9.39.0",
  "typescript-eslint": "^8.0.0"
}
```

Run `pnpm install` at repo root.

- [ ] **Step 3: Fix lint violations**

```bash
cd e:\cursimob
pnpm --filter @cursimob/shared lint
pnpm --filter @cursimob/worker lint
```

- [ ] **Step 4: Update CI**

Replace single API lint step with:
```yaml
- run: pnpm lint
```

Or explicit:
```yaml
- run: pnpm --filter @cursimob/api lint
- run: pnpm --filter @cursimob/worker lint
- run: pnpm --filter @cursimob/shared lint
```

- [ ] **Step 5: Commit**

```bash
git commit -m "chore: add eslint to shared and worker packages"
```

---

## Phase 4: Targeted tests for critical paths

### Task 8: Worker `run-processor` unit tests

**Files:**
- Create: `apps/worker/src/run-processor.test.ts`

Focus on pure helpers first (extract if needed):
- `mapSdkTerminalStatus` already tested in `status-utils.test.ts`
- Test `finalizeCancelled` / `markError` / idempotent skip when run is terminal

- [ ] **Step 1: Extract testable helpers if needed**

If `processRunJob` is too integrated, extract:
```typescript
export function shouldSkipRun(run: { status: string; cursorRunId: string | null }): boolean
```

- [ ] **Step 2: Write tests with mocked db/redis**

```typescript
import { describe, expect, it } from "vitest";
import { shouldSkipRun } from "./run-processor.js";

describe("shouldSkipRun", () => {
  it("skips done runs", () => {
    expect(shouldSkipRun({ status: "done", cursorRunId: "x" })).toBe(true);
  });
});
```

- [ ] **Step 3: Run**

```bash
pnpm --filter @cursimob/worker test
```

- [ ] **Step 4: Commit**

```bash
git commit -m "test(worker): cover run-processor skip and error paths"
```

---

### Task 9: API route smoke tests (chat + usage)

**Files:**
- Create: `apps/api/src/modules/chat/routes.test.ts`
- Create: `apps/api/src/modules/usage/routes.test.ts`

Pattern: follow `apps/api/src/integration/health.test.ts` — build app with test deps, assert 401 without auth, 400 on bad body.

- [ ] **Step 1: Chat start run requires auth**

```typescript
it("POST /v1/agents/:id/runs returns 401 without token", async () => {
  const app = await buildApp();
  const res = await app.inject({
    method: "POST",
    url: "/v1/agents/agent-1/runs",
    payload: { prompt: "hi" },
  });
  expect(res.statusCode).toBe(401);
});
```

- [ ] **Step 2: Usage endpoint requires auth**

Similar for `GET /v1/me/usage`.

- [ ] **Step 3: Run**

```bash
pnpm --filter @cursimob/api test
```

- [ ] **Step 4: Commit**

```bash
git commit -m "test(api): add auth guards for chat and usage routes"
```

---

## Phase 5: Prevent regression (optional but recommended)

### Task 10: File length check script + CI

**Files:**
- Create: `tooling/scripts/check-file-length.mjs`
- Modify: `package.json` root scripts
- Modify: `.github/workflows/ci.yml`

- [ ] **Step 1: Add script**

```javascript
#!/usr/bin/env node
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const ROOT = process.cwd();
const LIMIT = 500;
const GLOBS = ["apps/mobile/lib", "apps/api/src", "apps/worker/src", "packages"];
const IGNORE = [/\.freezed\.dart$/, /\.g\.dart$/, /app_localizations/, /generated\//];

let violations = [];

function walk(dir) {
  for (const entry of readdirSync(dir)) {
    const path = join(dir, entry);
    const st = statSync(path);
    if (st.isDirectory()) {
      if (entry === "node_modules" || entry === "dist") continue;
      walk(path);
      continue;
    }
    if (!/\.(ts|dart)$/.test(entry)) continue;
    if (IGNORE.some((re) => re.test(path))) continue;
    const lines = readFileSync(path, "utf8").split("\n").length;
    if (lines > LIMIT) violations.push({ path, lines });
  }
}

for (const dir of GLOBS) walk(join(ROOT, dir));
if (violations.length) {
  console.error("Files over 500 lines:");
  for (const v of violations) console.error(`  ${v.lines}\t${v.path}`);
  process.exit(1);
}
```

- [ ] **Step 2: Wire into root `package.json`**

```json
"check:file-length": "node tooling/scripts/check-file-length.mjs"
```

- [ ] **Step 3: Add CI step after Phase 1–2 complete**

```yaml
- run: pnpm check:file-length
```

- [ ] **Step 4: Commit**

```bash
git commit -m "chore: add 500-line file length CI guard"
```

---

## Phase 6: Screen files trending toward 500 (backlog)

Do **not** block Phase 1–4 on these. Schedule when touching each feature:

| File | Suggested split |
|------|-----------------|
| `usage_screen.dart` (461) | `usage_summary_card.dart`, `usage_runs_list.dart` |
| `settings_screen.dart` (454) | `settings_account_section.dart`, `delete_account_dialog.dart` |
| `onboarding_screen.dart` (443) | one widget file per step |
| `repo_picker.dart` (425) | list vs. selection header |
| `chat_composer.dart` (417) | toolbar vs. input area |
| `sessions_screen.dart` (348) | list item + empty state |
| `model_picker_sheet.dart` (336) | model list vs. param editor |

Rule: when a file crosses **400 lines**, split on the next feature change.

---

## Execution order & milestones

| Milestone | Tasks | Done when |
|-----------|-------|-----------|
| M1 — Chat compliant | 1–5 | All chat presentation files ≤ 500 lines; tests green |
| M2 — Theme compliant | 6 | `theme.dart` ≤ 500 lines |
| M3 — Lint compliant | 7 | `pnpm lint` passes locally + CI |
| M4 — Test gaps closed | 8–9 | Worker + API route tests in CI |
| M5 — Guardrails | 10 | CI fails on new >500-line hand-written files |

**Estimated effort:** M1 ≈ 2–3 hours, M2 ≈ 30 min, M3 ≈ 1 hour, M4 ≈ 2 hours, M5 ≈ 30 min.

---

## Rollback strategy

Each task is one commit. If a split breaks hot reload or WS streaming:

```bash
git revert HEAD
```

Do not mix refactor with feature changes in the same commit.

---

## Definition of done (whole plan)

- [ ] No hand-written source file in `apps/` or `packages/` exceeds **500 lines** (excluding generated)
- [ ] `pnpm lint`, `pnpm typecheck`, `pnpm test`, `flutter analyze`, `flutter test` all pass
- [ ] `CONTRIBUTING.md` file-size rule matches reality
- [ ] Chat feature follows `data/` / `domain/` / `presentation/` like other features
