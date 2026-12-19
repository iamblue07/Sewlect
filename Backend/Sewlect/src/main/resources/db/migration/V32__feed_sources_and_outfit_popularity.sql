ALTER TABLE feed_entries ADD COLUMN source text NOT NULL DEFAULT 'FOR_YOU';

ALTER TABLE feed_entries ADD CONSTRAINT chk_feed_entries_source
    CHECK (source IN ('FOR_YOU', 'NEW_STYLES', 'LIKED_BY_OTHERS'));

CREATE TABLE outfit_popularity (
    outfit_id    uuid      NOT NULL PRIMARY KEY REFERENCES outfits (id) ON DELETE CASCADE,
    likes_total  int       NOT NULL,
    likes_recent int       NOT NULL,
    refreshed_at timestamp NOT NULL
);

CREATE INDEX idx_outfit_popularity_recent ON outfit_popularity (likes_recent DESC, likes_total DESC);
