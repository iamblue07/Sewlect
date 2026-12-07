CREATE TABLE admin_jobs (
    id                          uuid PRIMARY KEY,
    type                        text NOT NULL,
    conflict_group              text NOT NULL,
    status                      text NOT NULL,
    parameters                  jsonb NOT NULL,
    total                       bigint NOT NULL,
    processed                   bigint NOT NULL DEFAULT 0,
    failed                      bigint NOT NULL DEFAULT 0,
    processed_at_attempt_start  bigint NOT NULL DEFAULT 0,
    attempt                     integer NOT NULL DEFAULT 1,
    started_by                  uuid REFERENCES users (id) ON DELETE SET NULL,
    cancel_requested            boolean NOT NULL DEFAULT false,
    checkpoint                  text,
    recent_errors               jsonb NOT NULL DEFAULT '[]'::jsonb,
    summary                     jsonb NOT NULL DEFAULT '{}'::jsonb,
    error_message               text,
    created_at                  timestamp NOT NULL,
    updated_at                  timestamp,
    started_at                  timestamp,
    last_progress_at            timestamp,
    finished_at                 timestamp
);

CREATE UNIQUE INDEX uq_admin_jobs_active_type
    ON admin_jobs (type) WHERE status IN ('QUEUED', 'RUNNING', 'CANCELLING');

CREATE UNIQUE INDEX uq_admin_jobs_active_conflict_group
    ON admin_jobs (conflict_group) WHERE status IN ('QUEUED', 'RUNNING', 'CANCELLING');

CREATE INDEX idx_admin_jobs_created_at_id ON admin_jobs (created_at DESC, id DESC);
