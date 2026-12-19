ALTER TABLE user_profiles
    ADD COLUMN match_current_season boolean NOT NULL DEFAULT true;

ALTER TABLE outfits
    ADD COLUMN formality_score numeric(6, 4),
    ADD COLUMN pattern_score numeric(6, 4),
    ADD COLUMN score_version smallint NOT NULL DEFAULT 1;

ALTER TABLE products
    ADD COLUMN open_retire boolean NOT NULL DEFAULT false;

UPDATE products p
SET open_retire = true
FROM (SELECT DISTINCT ON (a.product_id) a.product_id, a.verdict, a.review_status
      FROM catalog_audits a
      ORDER BY a.product_id, a.created_at DESC, a.id DESC) latest
WHERE latest.product_id = p.id
  AND latest.verdict = 'RETIRE'
  AND latest.review_status = 'OPEN';

CREATE INDEX idx_feed_entries_user_position ON feed_entries (user_id, position);

CREATE INDEX idx_feed_entries_unseen_outfit ON feed_entries (outfit_id) WHERE shown_at IS NULL;

CREATE INDEX idx_outfits_score_version_pending ON outfits (id) WHERE score_version < 2;
