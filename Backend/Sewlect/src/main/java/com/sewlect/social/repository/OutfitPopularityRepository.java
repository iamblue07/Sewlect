package com.sewlect.social.repository;

import com.sewlect.catalog.support.CatalogSqlFragments;
import com.sewlect.social.entity.OutfitPopularity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface OutfitPopularityRepository extends JpaRepository<OutfitPopularity, UUID> {

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(value = """
            INSERT INTO outfit_popularity (outfit_id, likes_total, likes_recent, refreshed_at)
            SELECT i.outfit_id, count(*), count(*) FILTER (WHERE i.created_at >= :recentSince),
                   CAST(:refreshedAt AS timestamp)
            FROM user_outfit_interactions i
            WHERE i.interaction_type = 'LIKE'
            GROUP BY i.outfit_id
            ORDER BY i.outfit_id
            ON CONFLICT (outfit_id) DO UPDATE
            SET likes_total = excluded.likes_total,
                likes_recent = excluded.likes_recent,
                refreshed_at = excluded.refreshed_at
            """, nativeQuery = true)
    int upsertLikeCounts(@Param("recentSince") LocalDateTime recentSince,
                         @Param("refreshedAt") LocalDateTime refreshedAt);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(value = """
            DELETE FROM outfit_popularity pop
            WHERE NOT EXISTS (SELECT 1 FROM user_outfit_interactions i
                              WHERE i.outfit_id = pop.outfit_id AND i.interaction_type = 'LIKE')
            """, nativeQuery = true)
    int deleteUnliked();

    long countByLikesRecentGreaterThanEqual(int minLikes);

    @Query("SELECT max(p.refreshedAt) FROM OutfitPopularity p")
    Optional<LocalDateTime> findLatestRefresh();

    @Query(value = """
            SELECT pop.outfit_id
            FROM outfit_popularity pop
            WHERE pop.likes_recent >= :minLikes
              AND NOT EXISTS (SELECT 1 FROM user_outfit_interactions i
                              WHERE i.user_id = :userId AND i.outfit_id = pop.outfit_id
                                AND i.interaction_type = 'LIKE')
              AND NOT EXISTS (SELECT 1 FROM feed_entries f
                              WHERE f.user_id = :userId AND f.outfit_id = pop.outfit_id)
              AND NOT EXISTS (SELECT 1 FROM outfit_items oi
                              JOIN products p ON p.id = oi.product_id
                              WHERE oi.outfit_id = pop.outfit_id
                                AND NOT (COALESCE(p.base_price <= :priceCeiling, false) AND
            """ + CatalogSqlFragments.OUTFIT_READY + """
                                ))
            ORDER BY pop.likes_recent DESC, pop.likes_total DESC, pop.outfit_id
            LIMIT :limit
            """, nativeQuery = true)
    List<UUID> findCandidateOutfitIds(@Param("userId") UUID userId,
                                      @Param("priceCeiling") BigDecimal priceCeiling,
                                      @Param("minLikes") int minLikes,
                                      @Param("limit") int limit);
}
