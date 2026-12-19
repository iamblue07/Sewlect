package com.sewlect.feed.repository;

import com.sewlect.feed.entity.FeedEntry;
import org.springframework.data.domain.Limit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

public interface FeedEntryRepository extends JpaRepository<FeedEntry, UUID> {

    String QUEUE_LOCK_KEY = "hashtextextended('feed-queue:' || CAST(:userId AS text), 0)";

    long countByUserIdAndShownAtIsNull(UUID userId);

    long countByUserIdAndShownAtIsNullAndPositionGreaterThan(UUID userId, long position);

    @Query("""
            SELECT f FROM FeedEntry f
            JOIN FETCH f.outfit
            WHERE f.user.id = :userId AND f.shownAt IS NULL
            ORDER BY f.position
            """)
    List<FeedEntry> findFirstUnseen(@Param("userId") UUID userId, Limit limit);

    @Query("""
            SELECT f FROM FeedEntry f
            JOIN FETCH f.outfit
            WHERE f.user.id = :userId AND f.shownAt IS NULL AND f.position > :after
            ORDER BY f.position
            """)
    List<FeedEntry> findUnseenAfter(@Param("userId") UUID userId, @Param("after") long after, Limit limit);

    @Query("SELECT f.outfit.id FROM FeedEntry f WHERE f.user.id = :userId AND f.outfit.id IN :outfitIds")
    List<UUID> findOutfitIdsByUserIdAndOutfitIdIn(@Param("userId") UUID userId,
                                                  @Param("outfitIds") Collection<UUID> outfitIds);

    @Query(value = "SELECT 1 FROM pg_advisory_xact_lock(" + QUEUE_LOCK_KEY + ")", nativeQuery = true)
    Integer lockQueue(@Param("userId") UUID userId);

    @Modifying(flushAutomatically = true)
    @Query(value = """
            INSERT INTO feed_entries (id, user_id, outfit_id, rank_score, source, created_at)
            VALUES (:id, :userId, :outfitId, :rankScore, :source, :createdAt)
            ON CONFLICT ON CONSTRAINT uq_feed_entries_user_outfit DO NOTHING
            """, nativeQuery = true)
    int insertIfAbsent(@Param("id") UUID id,
                       @Param("userId") UUID userId,
                       @Param("outfitId") UUID outfitId,
                       @Param("rankScore") BigDecimal rankScore,
                       @Param("source") String source,
                       @Param("createdAt") LocalDateTime createdAt);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("DELETE FROM FeedEntry f WHERE f.user.id = :userId AND f.shownAt IS NULL")
    int deleteByUserIdAndShownAtIsNull(@Param("userId") UUID userId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("DELETE FROM FeedEntry f WHERE f.outfit.id IN :outfitIds AND f.shownAt IS NULL")
    int deleteUnseenByOutfitIdIn(@Param("outfitIds") Collection<UUID> outfitIds);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE FeedEntry f SET f.shownAt = :shownAt WHERE f.id IN :ids")
    void markShown(@Param("ids") List<UUID> ids, @Param("shownAt") LocalDateTime shownAt);

    @Query(value = """
            SELECT DISTINCT f.outfit_id
            FROM feed_entries f
            WHERE f.shown_at IS NULL AND f.outfit_id > :after
            ORDER BY f.outfit_id
            LIMIT :limit
            """, nativeQuery = true)
    List<UUID> findUnseenOutfitIdsAfter(@Param("after") UUID after, @Param("limit") int limit);

    @Query(value = "SELECT count(DISTINCT f.outfit_id) FROM feed_entries f WHERE f.shown_at IS NULL", nativeQuery = true)
    long countUnseenOutfits();

    @Query(value = """
            SELECT recent.outfit_id AS "outfitId", oi.product_id AS "productId"
            FROM (SELECT f.outfit_id, f.position
                  FROM feed_entries f
                  WHERE f.user_id = :userId
                  ORDER BY f.position DESC
                  LIMIT :limit) recent
            JOIN outfit_items oi ON oi.outfit_id = recent.outfit_id
            ORDER BY recent.position DESC
            """, nativeQuery = true)
    List<RecentFeedItem> findRecentItems(@Param("userId") UUID userId, @Param("limit") int limit);

    interface RecentFeedItem {

        UUID getOutfitId();

        UUID getProductId();
    }
}
