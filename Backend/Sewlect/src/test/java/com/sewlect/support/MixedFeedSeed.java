package com.sewlect.support;

import jakarta.persistence.EntityManager;

import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

public final class MixedFeedSeed {

    private MixedFeedSeed() {
    }

    public static void tagSeededProducts(EntityManager entityManager) {
        entityManager.createNativeQuery("""
                        INSERT INTO product_style_tags (id, product_id, style_tag_id)
                        SELECT gen_random_uuid(), p.id, t.id
                        FROM (SELECT id, row_number() OVER (ORDER BY external_id) AS n
                              FROM products WHERE external_id LIKE :prefix) p
                        JOIN (SELECT id, row_number() OVER (ORDER BY name) - 1 AS k, count(*) OVER () AS total
                              FROM style_tags) t ON t.k = p.n % t.total
                        """)
                .setParameter("prefix", EngineCatalogSeed.EXTERNAL_ID_PREFIX + "%")
                .executeUpdate();
    }

    public static UUID shopper(EntityManager entityManager) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO users (id, email, password_hash, role, created_at)
                        VALUES (:id, :email, 'hash', 'USER', now())
                        """)
                .setParameter("id", id)
                .setParameter("email", id + "@mixed-feed.test")
                .executeUpdate();
        entityManager.createNativeQuery("""
                        INSERT INTO user_style_preferences (id, user_id, style_tag_id)
                        SELECT gen_random_uuid(), :userId, id FROM style_tags ORDER BY name LIMIT 1
                        """)
                .setParameter("userId", id)
                .executeUpdate();
        return id;
    }

    public static void likeByTwoOthers(EntityManager entityManager, List<UUID> outfitIds) {
        for (int i = 0; i < 2; i++) {
            UUID fan = shopper(entityManager);
            for (UUID outfitId : outfitIds) {
                entityManager.createNativeQuery("""
                                INSERT INTO user_outfit_interactions (id, user_id, outfit_id, interaction_type,
                                    created_at)
                                VALUES (gen_random_uuid(), :userId, :outfitId, 'LIKE', :createdAt)
                                """)
                        .setParameter("userId", fan)
                        .setParameter("outfitId", outfitId)
                        .setParameter("createdAt", LocalDateTime.now(ZoneOffset.UTC).minusDays(1))
                        .executeUpdate();
            }
        }
    }

    public static void clear(EntityManager entityManager) {
        entityManager.createNativeQuery("""
                        DELETE FROM user_outfit_interactions
                        WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@mixed-feed.test')
                        """).executeUpdate();
        entityManager.createNativeQuery("DELETE FROM users WHERE email LIKE '%@mixed-feed.test'").executeUpdate();
        EngineCatalogSeed.clear(entityManager);
    }
}
