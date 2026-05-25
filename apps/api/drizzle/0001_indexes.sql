CREATE INDEX IF NOT EXISTS runs_agent_status_idx ON runs (agent_id, status);
CREATE INDEX IF NOT EXISTS runs_status_started_idx ON runs (status, started_at);
