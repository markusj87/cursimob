import {
  pgTable,
  uuid,
  text,
  timestamp,
  boolean,
  jsonb,
  integer,
  numeric,
  uniqueIndex,
  index,
  primaryKey,
} from "drizzle-orm/pg-core";

/** Application users with locale and onboarding progress. */
export const users = pgTable("users", {
  id: uuid("id").primaryKey(),
  email: text("email").notNull().unique(),
  passwordHash: text("password_hash").notNull(),
  locale: text("locale").notNull().default("en"),
  theme: text("theme").notNull().default("dark"),
  onboardingStep: integer("onboarding_step").notNull().default(0),
  createdAt: timestamp("created_at", { withTimezone: true })
    .notNull()
    .defaultNow(),
});

/** Rotating refresh tokens stored as hashes only. */
export const refreshTokens = pgTable(
  "refresh_tokens",
  {
    id: uuid("id").primaryKey(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    replacedBy: uuid("replaced_by"),
    revokedAt: timestamp("revoked_at", { withTimezone: true }),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [index("refresh_tokens_user_id_idx").on(t.userId)],
);

/** Encrypted Cursor API keys — one per user. */
export const cursorKeys = pgTable("cursor_keys", {
  userId: uuid("user_id")
    .primaryKey()
    .references(() => users.id, { onDelete: "cascade" }),
  ciphertext: text("ciphertext").notNull(),
  nonce: text("nonce").notNull(),
  authTag: text("auth_tag").notNull(),
  wrappedDataKey: text("wrapped_data_key").notNull(),
  maskedSuffix: text("masked_suffix").notNull(),
  valid: boolean("valid").notNull().default(false),
  validatedAt: timestamp("validated_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true })
    .notNull()
    .defaultNow(),
});

/** Maps app sessions to Cursor cloud agents. */
export const agents = pgTable(
  "agents",
  {
    id: uuid("id").primaryKey(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    cursorAgentId: text("cursor_agent_id").notNull(),
    repoUrl: text("repo_url").notNull(),
    baseBranch: text("base_branch").notNull().default("main"),
    title: text("title").notNull(),
    defaultModel: text("default_model").notNull().default("composer-2.5"),
    defaultParams: jsonb("default_params").$type<
      Array<{ id: string; value: string }>
    >(),
    defaultMode: text("default_mode").notNull().default("agent"),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
    archivedAt: timestamp("archived_at", { withTimezone: true }),
  },
  (t) => [index("agents_user_id_idx").on(t.userId)],
);

/** Agent runs tracked locally and synced with Cursor SDK. */
export const runs = pgTable(
  "runs",
  {
    id: uuid("id").primaryKey(),
    agentId: uuid("agent_id")
      .notNull()
      .references(() => agents.id, { onDelete: "cascade" }),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    status: text("status").notNull().default("queued"),
    model: text("model"),
    params: jsonb("params").$type<Array<{ id: string; value: string }>>(),
    mode: text("mode").notNull().default("agent"),
    runInput: jsonb("run_input").$type<{
      images?: Array<{ data: string; mimeType: string }>;
      skills?: Record<string, { description: string; prompt: string }>;
    }>(),
    prompt: text("prompt").notNull(),
    idempotencyKey: text("idempotency_key").notNull(),
    cursorRunId: text("cursor_run_id"),
    prUrl: text("pr_url"),
    prBranch: text("pr_branch"),
    usage: jsonb("usage").$type<Record<string, number>>(),
    costUsd: numeric("cost_usd"),
    durationMs: integer("duration_ms"),
    startedAt: timestamp("started_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    errorCode: text("error_code"),
    errorPayload: jsonb("error_payload").$type<Record<string, unknown>>(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [
    index("runs_user_id_idx").on(t.userId),
    index("runs_agent_id_started_idx").on(t.agentId, t.startedAt),
    index("runs_agent_status_idx").on(t.agentId, t.status),
    index("runs_status_started_idx").on(t.status, t.startedAt),
    index("runs_user_created_idx").on(t.userId, t.createdAt),
    uniqueIndex("runs_agent_idempotency_idx").on(
      t.agentId,
      t.idempotencyKey,
    ),
  ],
);

/** Chat messages persisted per run. */
export const messages = pgTable(
  "messages",
  {
    id: uuid("id").primaryKey(),
    runId: uuid("run_id")
      .notNull()
      .references(() => runs.id, { onDelete: "cascade" }),
    role: text("role").notNull(),
    content: text("content").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [index("messages_run_id_idx").on(t.runId)],
);

/** Ordered stream events for replay and WebSocket fan-out. */
export const runEvents = pgTable(
  "run_events",
  {
    runId: uuid("run_id")
      .notNull()
      .references(() => runs.id, { onDelete: "cascade" }),
    seq: integer("seq").notNull(),
    type: text("type").notNull(),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [primaryKey({ columns: [t.runId, t.seq] }), index("run_events_created_at_idx").on(t.createdAt), index("run_events_run_type_idx").on(t.runId, t.type)],
);

/** Optional soft spend/token ceilings. */
export const budgets = pgTable(
  "budgets",
  {
    id: uuid("id").primaryKey(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    agentId: uuid("agent_id").references(() => agents.id, {
      onDelete: "cascade",
    }),
    period: text("period").notNull(),
    tokenCeiling: integer("token_ceiling").notNull(),
    warnAtPct: integer("warn_at_pct").notNull().default(80),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [index("budgets_user_id_idx").on(t.userId), index("budgets_user_agent_period_idx").on(t.userId, t.agentId, t.period)],
);

/** Single-use password reset tokens stored as hashes only. */
export const passwordResetTokens = pgTable(
  "password_reset_tokens",
  {
    id: uuid("id").primaryKey(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    usedAt: timestamp("used_at", { withTimezone: true }),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [
    index("password_reset_tokens_user_id_idx").on(t.userId),
    index("password_reset_tokens_token_hash_idx").on(t.tokenHash),
  ],
);

/** Append-only audit trail for sensitive actions. */
export const auditLog = pgTable(
  "audit_log",
  {
    id: uuid("id").primaryKey(),
    userId: uuid("user_id").references(() => users.id, {
      onDelete: "set null",
    }),
    action: text("action").notNull(),
    ip: text("ip"),
    userAgent: text("ua"),
    payload: jsonb("payload").$type<Record<string, unknown>>(),
    createdAt: timestamp("created_at", { withTimezone: true })
      .notNull()
      .defaultNow(),
  },
  (t) => [index("audit_log_user_id_idx").on(t.userId)],
);
