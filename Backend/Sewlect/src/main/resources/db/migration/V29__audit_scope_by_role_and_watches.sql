UPDATE products SET garment_role = 'ACCESSORY' WHERE article_type = 'Watches' AND garment_role IS NULL;

DROP INDEX idx_products_audit_pending;

CREATE INDEX idx_products_audit_pending
    ON products (id)
    WHERE audited_at IS NULL AND retired_at IS NULL AND description IS NOT NULL
      AND garment_role IS NOT NULL;
