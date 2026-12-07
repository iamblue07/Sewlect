ALTER TABLE products ADD COLUMN retired_at timestamp;
ALTER TABLE products ADD COLUMN retired_by uuid REFERENCES users (id) ON DELETE SET NULL;
ALTER TABLE products ADD COLUMN text_embedding_next vector(2000);
