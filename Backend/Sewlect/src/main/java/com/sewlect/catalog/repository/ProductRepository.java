package com.sewlect.catalog.repository;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearProfileMode;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import jakarta.persistence.LockModeType;
import jakarta.transaction.Transactional;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ProductRepository extends JpaRepository<Product, UUID> {

    String HALFVEC_TYPE = "halfvec(" + Product.TEXT_EMBEDDING_DIMENSIONS + ")";

    String NEAREST_TO_REFERENCE = "ORDER BY CAST(p.text_embedding AS " + HALFVEC_TYPE + ")"
            + " <=> CAST(:reference AS " + HALFVEC_TYPE + ") LIMIT :limit";

    String AUDIT_PENDING_SCOPE = """
            WHERE p.description IS NOT NULL
              AND p.retired_at IS NULL
              AND p.garment_role IS NOT NULL
              AND p.audited_at IS NULL
            """;

    String OUTFIT_ELIGIBLE = """
             p.description IS NOT NULL
              AND p.garment_role IS NOT NULL
              AND p.primary_color IS NOT NULL
              AND p.text_embedding IS NOT NULL
              AND p.retired_at IS NULL
              AND p.audited_at IS NOT NULL
              AND NOT p.open_retire
            """;

    String OUTFIT_READY = OUTFIT_ELIGIBLE + " AND p.wear_profiled_at IS NOT NULL ";

    String WEAR_PROFILE_SCOPE = " WHERE " + OUTFIT_ELIGIBLE + """
              AND ((:unprofiled AND p.wear_profiled_at IS NULL) OR (:profiled AND p.wear_profiled_at < :cutoff))
            """;

    String MANUAL_WARMTH = " warmth IS NOT NULL AND wear_profile_meta -> 'warmth' ->> 'source' = 'MANUAL' ";
    String MANUAL_FORMALITY =
            " formality_level IS NOT NULL AND wear_profile_meta -> 'formalityLevel' ->> 'source' = 'MANUAL' ";
    String MANUAL_TRADITION = " tradition IS NOT NULL AND wear_profile_meta -> 'tradition' ->> 'source' = 'MANUAL' ";
    String MANUAL_PATTERN =
            " pattern_level IS NOT NULL AND wear_profile_meta -> 'patternLevel' ->> 'source' = 'MANUAL' ";
    String MANUAL_LAYER = " layer_type IS NOT NULL AND wear_profile_meta -> 'layerType' ->> 'source' = 'MANUAL' ";
    String MANUAL_LENGTH =
            " garment_length IS NOT NULL AND wear_profile_meta -> 'garmentLength' ->> 'source' = 'MANUAL' ";

    String REAUDIT_SCOPE = """
            WHERE p.description IS NOT NULL
              AND p.retired_at IS NULL
              AND p.garment_role IS NOT NULL
              AND (p.audited_at IS NULL
                   OR EXISTS (
                       SELECT 1 FROM (
                           SELECT a.review_status, a.reviewed_by, a.job_id FROM catalog_audits a
                           WHERE a.product_id = p.id
                           ORDER BY a.created_at DESC, a.id DESC
                           LIMIT 1) latest
                       WHERE (latest.review_status = 'OPEN'
                              OR (latest.review_status = 'DISMISSED' AND latest.reviewed_by IS NULL))
                         AND latest.job_id IS DISTINCT FROM :jobId))
            """;

    @Query("SELECT p.externalId FROM Product p")
    List<String> findAllExternalIds();

    @Query("SELECT DISTINCT p.occasion FROM Product p WHERE p.occasion IS NOT NULL ORDER BY p.occasion")
    List<String> findDistinctOccasions();

    Optional<Product> findFirstByDescriptionIsNullOrderByCreatedAtAsc();

    Optional<Product> findFirstByDescriptionIsNullAndIdNotInOrderByCreatedAtAsc(Collection<UUID> excludedIds);

    long countByDescriptionIsNotNull();

    List<Product> findAllByDescriptionIsNotNullAndTextEmbeddingIsNull(Limit limit);

    List<Product> findAllByDescriptionIsNotNullAndTextEmbeddingIsNullAndIdNotIn(Collection<UUID> excludedIds, Limit limit);

    long countByTextEmbeddingIsNotNull();

    List<Product> findAllByGarmentRoleIsNull(Limit limit);

    List<Product> findAllByGarmentRoleIsNullAndIdNotIn(Collection<UUID> excludedIds, Limit limit);

    @Transactional
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE Product p SET p.garmentRole = :role WHERE p.id IN :ids")
    int updateGarmentRoleByIdIn(@Param("role") GarmentRole role, @Param("ids") Collection<UUID> ids);

    @Query(value = """
            SELECT p.id AS id, p.garment_role AS "garmentRole", p.article_type AS "articleType",
                   p.primary_color AS "primaryColor", p.warmth AS warmth,
                   (SELECT pst.style_tag_id FROM product_style_tags pst
                    WHERE pst.product_id = p.id ORDER BY pst.style_tag_id LIMIT 1) AS "firstStyleTagId"
            FROM products p
            WHERE """ + OUTFIT_READY + """
              AND p.garment_role IN (:roles)
              AND p.gender IN (:genders)
              AND p.base_price <= :priceCeiling
            """, nativeQuery = true)
    List<StartPieceRow> findStartPieces(@Param("roles") Collection<String> roles,
                                        @Param("genders") Collection<String> genders,
                                        @Param("priceCeiling") BigDecimal priceCeiling);

    @Query(value = """
            SELECT count(*) AS products,
                   count(*) FILTER (WHERE description IS NOT NULL) AS enriched,
                   count(*) FILTER (WHERE text_embedding IS NOT NULL) AS embedded,
                   count(*) FILTER (WHERE description IS NOT NULL AND text_embedding IS NULL) AS missing,
                   count(*) FILTER (WHERE retired_at IS NOT NULL) AS retired,
                   count(*) FILTER (WHERE description IS NOT NULL AND retired_at IS NULL
                                    AND garment_role IS NOT NULL) AS auditable,
                   count(*) FILTER (WHERE description IS NOT NULL AND retired_at IS NULL
                                    AND garment_role IS NOT NULL AND audited_at IS NOT NULL) AS audited,
                   count(*) FILTER (WHERE """ + OUTFIT_ELIGIBLE + """
                   ) AS "wearProfilable",
                   count(*) FILTER (WHERE """ + OUTFIT_READY + """
                   ) AS "wearProfiled"
            FROM products p
            """, nativeQuery = true)
    ProductCounts countProductStates();

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT p FROM Product p WHERE p.id = :id")
    Optional<Product> findForUpdate(@Param("id") UUID id);

    @Query("SELECT p.id FROM Product p WHERE p.retiredAt IS NOT NULL")
    List<UUID> findRetiredIds();

    @Query(value = "SELECT p.* FROM products p " + AUDIT_PENDING_SCOPE + " AND p.id > :after ORDER BY p.id LIMIT :limit",
            nativeQuery = true)
    List<Product> findAuditPendingAfter(@Param("after") UUID after, @Param("limit") int limit);

    @Query(value = "SELECT count(*) FROM products p " + AUDIT_PENDING_SCOPE, nativeQuery = true)
    long countAuditPending();

    @Query(value = "SELECT p.* FROM products p " + REAUDIT_SCOPE + " AND p.id > :after ORDER BY p.id LIMIT :limit",
            nativeQuery = true)
    List<Product> findReauditableAfter(@Param("after") UUID after, @Param("limit") int limit,
                                       @Param("jobId") UUID jobId);

    @Query(value = "SELECT count(*) FROM products p " + REAUDIT_SCOPE, nativeQuery = true)
    long countReauditable(@Param("jobId") UUID jobId);

    default List<Product> findAuditableAfter(UUID after, int limit, boolean reaudit, UUID jobId) {
        return reaudit ? findReauditableAfter(after, limit, jobId) : findAuditPendingAfter(after, limit);
    }

    default long countAuditable(boolean reaudit, UUID jobId) {
        return reaudit ? countReauditable(jobId) : countAuditPending();
    }

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE Product p SET p.auditedAt = :auditedAt WHERE p.id = :id")
    int markAudited(@Param("id") UUID id, @Param("auditedAt") LocalDateTime auditedAt);

    @Query("""
            SELECT p.id FROM Product p
            WHERE p.retiredAt IS NULL AND p.articleType IN :articleTypes
              AND (p.usage IS NULL OR p.usage <> :pin) AND p.id > :after
            ORDER BY p.id
            """)
    List<UUID> findUsagePinViolationsAfter(@Param("articleTypes") Collection<String> articleTypes,
                                           @Param("pin") String pin, @Param("after") UUID after, Limit limit);

    @Query("""
            SELECT COUNT(p) FROM Product p
            WHERE p.retiredAt IS NULL AND p.articleType IN :articleTypes AND (p.usage IS NULL OR p.usage <> :pin)
            """)
    long countUsagePinViolations(@Param("articleTypes") Collection<String> articleTypes, @Param("pin") String pin);

    @Query(value = "SELECT p.* FROM products p " + WEAR_PROFILE_SCOPE + " AND p.id > :after ORDER BY p.id LIMIT :limit",
            nativeQuery = true)
    List<Product> findWearProfilableAfter(@Param("after") UUID after, @Param("limit") int limit,
                                          @Param("unprofiled") boolean unprofiled,
                                          @Param("profiled") boolean profiled,
                                          @Param("cutoff") LocalDateTime cutoff);

    @Query(value = "SELECT count(*) FROM products p " + WEAR_PROFILE_SCOPE, nativeQuery = true)
    long countWearProfilable(@Param("unprofiled") boolean unprofiled, @Param("profiled") boolean profiled,
                             @Param("cutoff") LocalDateTime cutoff);

    default List<Product> findWearProfilableAfter(UUID after, int limit, WearProfileMode mode, LocalDateTime cutoff) {
        return findWearProfilableAfter(after, limit, mode.includesUnprofiled(), mode.includesProfiled(), cutoff);
    }

    default long countWearProfilable(WearProfileMode mode, LocalDateTime cutoff) {
        return countWearProfilable(mode.includesUnprofiled(), mode.includesProfiled(), cutoff);
    }

    @Modifying(flushAutomatically = true)
    @Query(value = """
            UPDATE products p
            SET open_retire = latest.is_open
            FROM (SELECT COALESCE((
                      SELECT a.verdict = 'RETIRE' AND a.review_status = 'OPEN' FROM catalog_audits a
                      WHERE a.product_id = :productId
                      ORDER BY a.created_at DESC, a.id DESC
                      LIMIT 1), false) AS is_open) latest
            WHERE p.id = :productId AND p.open_retire <> latest.is_open
            """, nativeQuery = true)
    int refreshOpenRetire(@Param("productId") UUID productId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(value = """
            UPDATE products
            SET warmth = CASE WHEN """ + MANUAL_WARMTH + """
                         THEN warmth ELSE CAST(:warmth AS text) END,
                formality_level = CASE WHEN """ + MANUAL_FORMALITY + """
                                  THEN formality_level ELSE CAST(:formalityLevel AS text) END,
                tradition = CASE WHEN """ + MANUAL_TRADITION + """
                            THEN tradition ELSE CAST(:tradition AS text) END,
                pattern_level = CASE WHEN """ + MANUAL_PATTERN + """
                                THEN pattern_level ELSE CAST(:patternLevel AS text) END,
                layer_type = CASE WHEN """ + MANUAL_LAYER + """
                             THEN layer_type ELSE CAST(:layerType AS text) END,
                garment_length = CASE WHEN """ + MANUAL_LENGTH + """
                                 THEN garment_length ELSE CAST(:garmentLength AS text) END,
                wear_profile_meta = CAST(:meta AS jsonb) || jsonb_strip_nulls(jsonb_build_object(
                        'warmth', CASE WHEN """ + MANUAL_WARMTH + """
                                  THEN wear_profile_meta -> 'warmth' END,
                        'formalityLevel', CASE WHEN """ + MANUAL_FORMALITY + """
                                          THEN wear_profile_meta -> 'formalityLevel' END,
                        'tradition', CASE WHEN """ + MANUAL_TRADITION + """
                                     THEN wear_profile_meta -> 'tradition' END,
                        'patternLevel', CASE WHEN """ + MANUAL_PATTERN + """
                                        THEN wear_profile_meta -> 'patternLevel' END,
                        'layerType', CASE WHEN """ + MANUAL_LAYER + """
                                     THEN wear_profile_meta -> 'layerType' END,
                        'garmentLength', CASE WHEN """ + MANUAL_LENGTH + """
                                         THEN wear_profile_meta -> 'garmentLength' END)),
                wear_profiled_at = :profiledAt
            WHERE id = :id
              AND article_type IS NOT DISTINCT FROM CAST(:articleType AS text)
              AND usage IS NOT DISTINCT FROM CAST(:usage AS text)
              AND garment_role IS NOT DISTINCT FROM CAST(:garmentRole AS text)
            """, nativeQuery = true)
    int saveWearProfile(@Param("id") UUID id,
                        @Param("articleType") @Nullable String articleType,
                        @Param("usage") @Nullable String usage,
                        @Param("garmentRole") @Nullable String garmentRole,
                        @Param("warmth") @Nullable String warmth,
                        @Param("formalityLevel") @Nullable String formalityLevel,
                        @Param("tradition") @Nullable String tradition,
                        @Param("patternLevel") @Nullable String patternLevel,
                        @Param("layerType") @Nullable String layerType,
                        @Param("garmentLength") @Nullable String garmentLength,
                        @Param("meta") String meta,
                        @Param("profiledAt") LocalDateTime profiledAt);

    @Query("""
            SELECT p.gender AS term, COUNT(p) AS frequency FROM Product p
            WHERE p.gender IS NOT NULL GROUP BY p.gender ORDER BY COUNT(p) DESC, p.gender
            """)
    List<ValueFrequency> findGenderFrequencies();

    @Query("""
            SELECT p.articleType AS term, COUNT(p) AS frequency FROM Product p
            WHERE p.articleType IS NOT NULL GROUP BY p.articleType ORDER BY COUNT(p) DESC, p.articleType
            """)
    List<ValueFrequency> findArticleTypeFrequencies();

    @Query("""
            SELECT p.baseColour AS term, COUNT(p) AS frequency FROM Product p
            WHERE p.baseColour IS NOT NULL GROUP BY p.baseColour ORDER BY COUNT(p) DESC, p.baseColour
            """)
    List<ValueFrequency> findBaseColourFrequencies();

    @Query("""
            SELECT p.usage AS term, COUNT(p) AS frequency FROM Product p
            WHERE p.usage IS NOT NULL GROUP BY p.usage ORDER BY COUNT(p) DESC, p.usage
            """)
    List<ValueFrequency> findUsageFrequencies();

    boolean existsByGender(String gender);

    boolean existsByArticleType(String articleType);

    boolean existsByBaseColour(String baseColour);

    boolean existsByUsage(String usage);

    @Query("""
            SELECT p.masterCategory AS masterCategory, p.subCategory AS subCategory, COUNT(p) AS frequency
            FROM Product p WHERE p.articleType = :articleType
            GROUP BY p.masterCategory, p.subCategory
            ORDER BY COUNT(p) DESC
            """)
    List<CategoryPairing> findCategoryPairings(@Param("articleType") String articleType, Limit limit);

    interface ProductCounts {

        long getProducts();

        long getEnriched();

        long getEmbedded();

        long getMissing();

        long getRetired();

        long getAuditable();

        long getAudited();

        long getWearProfilable();

        long getWearProfiled();
    }

    interface StartPieceRow {

        UUID getId();

        String getGarmentRole();

        @Nullable String getArticleType();

        String getPrimaryColor();

        @Nullable String getWarmth();

        @Nullable UUID getFirstStyleTagId();
    }

    interface ValueFrequency {
        String getTerm();

        long getFrequency();
    }

    interface CategoryPairing {
        String getMasterCategory();

        String getSubCategory();

        long getFrequency();
    }
}
