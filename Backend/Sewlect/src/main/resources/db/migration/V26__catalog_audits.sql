CREATE TABLE catalog_audits (
    id               uuid PRIMARY KEY,
    job_id           uuid REFERENCES admin_jobs (id) ON DELETE SET NULL,
    product_id       uuid NOT NULL REFERENCES products (id) ON DELETE CASCADE,
    classifier_model text NOT NULL,
    thresholds       jsonb NOT NULL,
    scores           jsonb NOT NULL,
    suggestions      jsonb NOT NULL,
    score            numeric(6,4) NOT NULL,
    verdict          text NOT NULL,
    review_status    text NOT NULL,
    applied_changes  jsonb,
    reviewed_by      uuid REFERENCES users (id) ON DELETE SET NULL,
    reviewed_at      timestamp,
    created_at       timestamp NOT NULL,
    updated_at       timestamp
);

CREATE INDEX idx_catalog_audits_review_status_score ON catalog_audits (review_status, score, id);

CREATE INDEX idx_catalog_audits_product_id ON catalog_audits (product_id);

CREATE INDEX idx_catalog_audits_job_id ON catalog_audits (job_id);
