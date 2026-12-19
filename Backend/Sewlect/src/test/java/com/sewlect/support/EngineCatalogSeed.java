package com.sewlect.support;

import com.sewlect.catalog.entity.Product;
import jakarta.persistence.EntityManager;

public final class EngineCatalogSeed {

    public static final String EXTERNAL_ID_PREFIX = "engine-seed-";

    private EngineCatalogSeed() {
    }

    public static void seed(EntityManager entityManager, int perRole) {
        entityManager.createNativeQuery("SELECT setseed(0.42)").getSingleResult();
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, article_type, garment_role, gender, base_price,
                            primary_color, description, product_display_name, image_url, text_embedding, audited_at,
                            wear_profiled_at, warmth, formality_level, pattern_level, tradition, layer_type,
                            garment_length, created_at)
                        SELECT gen_random_uuid(), :prefix || i, seeded.article_type, seeded.role,
                               (ARRAY['Men', 'Women', 'Unisex'])[1 + (i / 6) % 3],
                               10 + (i * 7) % 90,
                               (ARRAY['Black', 'White', 'Navy Blue', 'Red', 'Green', 'Beige', 'Grey', 'Pink',
                                      'Yellow', 'Purple'])[1 + (i / 18) % 10],
                               'seeded piece', 'Seeded piece ' || i, 'https://example.com/' || i || '.jpg',
                               (SELECT l2_normalize(CAST(array_agg(random() - 0.5) AS vector))
                                FROM generate_series(1, :dimensions) WHERE i > 0),
                               now(), now(),
                               CASE WHEN seeded.role = 'ACCESSORY' THEN 'ANY'
                                    ELSE (ARRAY['LIGHT', 'MEDIUM', 'MEDIUM', 'HEAVY'])[1 + (i / 5) % 4] END,
                               (ARRAY['CASUAL', 'CASUAL', 'SMART', 'FORMAL'])[1 + (i / 11) % 4],
                               (ARRAY['PLAIN', 'PLAIN', 'SUBTLE', 'BOLD'])[1 + (i / 13) % 4],
                               'WESTERN',
                               CASE seeded.role
                                   WHEN 'TOP' THEN (ARRAY['UNDERLAYER', 'COLLARED', 'BULKY'])[1 + (i / 7) % 3]
                                   WHEN 'OUTERWEAR' THEN (ARRAY['OPEN', 'COAT', 'OPEN'])[1 + (i / 7) % 3]
                                   END,
                               CASE WHEN seeded.role IN ('BOTTOM', 'FULL_BODY')
                                    THEN (ARRAY['LONG', 'KNEE', 'LONG'])[1 + (i / 7) % 3] END,
                               now()
                        FROM generate_series(0, :total - 1) i
                        CROSS JOIN LATERAL (
                            SELECT (ARRAY['TOP', 'BOTTOM', 'FULL_BODY', 'FOOTWEAR', 'OUTERWEAR',
                                          'ACCESSORY'])[1 + i % 6] AS role,
                                   CASE i % 6
                                       WHEN 0 THEN (ARRAY['Tshirts', 'Shirts', 'Sweaters', 'Tops', 'Polos'])
                                           [1 + (i / 6) % 5]
                                       WHEN 1 THEN (ARRAY['Jeans', 'Trousers', 'Skirts', 'Track Pants'])
                                           [1 + (i / 6) % 4]
                                       WHEN 2 THEN (ARRAY['Dresses', 'Jumpsuit'])[1 + (i / 6) % 2]
                                       WHEN 3 THEN (ARRAY['Casual Shoes', 'Sneakers', 'Boots', 'Flats'])
                                           [1 + (i / 6) % 4]
                                       WHEN 4 THEN (ARRAY['Jackets', 'Coats', 'Blazers'])[1 + (i / 6) % 3]
                                       ELSE (ARRAY['Belts', 'Watches', 'Caps'])[1 + (i / 6) % 3]
                                   END AS article_type
                        ) seeded
                        """)
                .setParameter("prefix", EXTERNAL_ID_PREFIX)
                .setParameter("dimensions", Product.TEXT_EMBEDDING_DIMENSIONS)
                .setParameter("total", perRole * 6)
                .executeUpdate();
        entityManager.createNativeQuery("ANALYZE products").executeUpdate();
    }

    public static void clear(EntityManager entityManager) {
        entityManager.createNativeQuery("""
                        DELETE FROM feed_entries WHERE outfit_id IN (
                            SELECT oi.outfit_id FROM outfit_items oi JOIN products p ON p.id = oi.product_id
                            WHERE p.external_id LIKE :prefix)
                        """)
                .setParameter("prefix", EXTERNAL_ID_PREFIX + "%")
                .executeUpdate();
        entityManager.createNativeQuery("""
                        DELETE FROM outfits WHERE id IN (
                            SELECT oi.outfit_id FROM outfit_items oi JOIN products p ON p.id = oi.product_id
                            WHERE p.external_id LIKE :prefix)
                        """)
                .setParameter("prefix", EXTERNAL_ID_PREFIX + "%")
                .executeUpdate();
        entityManager.createNativeQuery("DELETE FROM products WHERE external_id LIKE :prefix")
                .setParameter("prefix", EXTERNAL_ID_PREFIX + "%")
                .executeUpdate();
    }
}
