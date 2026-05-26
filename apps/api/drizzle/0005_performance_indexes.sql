CREATE INDEX IF NOT EXISTS runs_user_created_idx ON runs (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS run_events_created_at_idx ON run_events (created_at);
CREATE INDEX IF NOT EXISTS run_events_run_type_idx ON run_events (run_id, type);
CREATE INDEX IF NOT EXISTS budgets_user_agent_period_idx ON budgets (user_id, agent_id, period);
