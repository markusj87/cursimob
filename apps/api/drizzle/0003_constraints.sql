CREATE UNIQUE INDEX IF NOT EXISTS runs_one_active_per_agent_idx
  ON runs (agent_id)
  WHERE status IN ('queued', 'running', 'cancelling');

CREATE TABLE IF NOT EXISTS run_event_seq (
  run_id uuid PRIMARY KEY REFERENCES runs(id) ON DELETE CASCADE,
  next_seq integer NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS refresh_tokens_token_hash_idx ON refresh_tokens (token_hash);

INSERT INTO run_event_seq (run_id, next_seq)
SELECT run_id, COALESCE(MAX(seq), 0)
FROM run_events
GROUP BY run_id
ON CONFLICT (run_id) DO NOTHING;
