ALTER TABLE products ADD COLUMN audited_at timestamp;

UPDATE products p
SET audited_at = latest.created_at
FROM (SELECT product_id, max(created_at) AS created_at
      FROM catalog_audits
      GROUP BY product_id) latest
WHERE p.id = latest.product_id;

CREATE INDEX idx_products_audit_pending
    ON products (id)
    WHERE audited_at IS NULL AND retired_at IS NULL AND description IS NOT NULL;

DELETE FROM ai_model_settings
WHERE role = 'CLASSIFIER' AND model LIKE 'typesafe/%';
