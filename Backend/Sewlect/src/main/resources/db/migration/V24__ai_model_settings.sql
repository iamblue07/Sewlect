CREATE TABLE ai_model_settings (
    role            text PRIMARY KEY,
    model           text NOT NULL,
    previous_active boolean NOT NULL DEFAULT false,
    updated_by      uuid REFERENCES users (id) ON DELETE SET NULL,
    updated_at      timestamp NOT NULL
);
