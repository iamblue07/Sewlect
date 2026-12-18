CREATE SEQUENCE feed_entry_position_seq AS bigint;

ALTER TABLE feed_entries ADD COLUMN position bigint;

UPDATE feed_entries f
SET position = ranked.position
FROM (SELECT id, row_number() OVER (ORDER BY created_at, rank_score DESC, id) AS position
      FROM feed_entries) ranked
WHERE f.id = ranked.id;

SELECT setval('feed_entry_position_seq', COALESCE((SELECT max(position) FROM feed_entries), 0) + 1, false);

ALTER TABLE feed_entries ALTER COLUMN position SET DEFAULT nextval('feed_entry_position_seq');
ALTER TABLE feed_entries ALTER COLUMN position SET NOT NULL;
ALTER SEQUENCE feed_entry_position_seq OWNED BY feed_entries.position;

DROP INDEX idx_feed_entries_user_rank_unseen;

CREATE INDEX idx_feed_entries_user_position_unseen ON feed_entries (user_id, position)
    WHERE shown_at IS NULL;

ALTER TABLE users
    ADD COLUMN free_tryon_request_id uuid
        CONSTRAINT fk_users_free_tryon_request REFERENCES tryon_requests (id) ON DELETE SET NULL;

CREATE UNIQUE INDEX uq_users_free_tryon_request_id ON users (free_tryon_request_id)
    WHERE free_tryon_request_id IS NOT NULL;

CREATE INDEX idx_users_email_prefix ON users (email text_pattern_ops);

ALTER TABLE products
    ADD COLUMN warmth text,
    ADD COLUMN formality_level text,
    ADD COLUMN tradition text,
    ADD COLUMN pattern_level text,
    ADD COLUMN layer_type text,
    ADD COLUMN garment_length text,
    ADD COLUMN wear_profiled_at timestamp,
    ADD COLUMN wear_profile_meta jsonb,
    ADD CONSTRAINT chk_products_warmth
        CHECK (warmth IN ('LIGHT', 'MEDIUM', 'HEAVY', 'ANY')),
    ADD CONSTRAINT chk_products_formality_level
        CHECK (formality_level IN ('ACTIVE', 'CASUAL', 'SMART', 'FORMAL')),
    ADD CONSTRAINT chk_products_tradition
        CHECK (tradition IN ('WESTERN', 'ETHNIC', 'UNIVERSAL')),
    ADD CONSTRAINT chk_products_pattern_level
        CHECK (pattern_level IN ('PLAIN', 'SUBTLE', 'BOLD')),
    ADD CONSTRAINT chk_products_layer_type
        CHECK (layer_type IS NULL
            OR (garment_role = 'TOP' AND layer_type IN ('UNDERLAYER', 'COLLARED', 'BULKY'))
            OR (garment_role = 'OUTERWEAR' AND layer_type IN ('OPEN', 'VEST', 'HOODED', 'COAT'))),
    ADD CONSTRAINT chk_products_garment_length
        CHECK (garment_length IS NULL
            OR (garment_role IN ('BOTTOM', 'FULL_BODY') AND garment_length IN ('SHORT', 'KNEE', 'LONG')));

CREATE INDEX idx_products_wear_profile_pending
    ON products (id)
    WHERE wear_profiled_at IS NULL AND retired_at IS NULL AND description IS NOT NULL
      AND garment_role IS NOT NULL;

DELETE FROM ai_model_settings
WHERE role = 'CLASSIFIER' AND model = 'nace-ai/drex-max';
