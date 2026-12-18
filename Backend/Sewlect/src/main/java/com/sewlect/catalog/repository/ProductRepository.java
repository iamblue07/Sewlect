package com.sewlect.catalog.repository;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import jakarta.transaction.Transactional;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.data.jpa.repository.JpaRepository;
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

    String WEAR_PROFILE_SCOPE = """
            WHERE p.description IS NOT NULL
              AND p.retired_at IS NULL
              AND p.garment_role IS NOT NULL
              AND (p.wear_profiled_at IS NULL OR (:reprofile AND p.wear_profiled_at < :cutoff))
            """;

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

    @Query("""
            SELECT p.id FROM Product p
            WHERE p.garmentRole = :role
              AND p.gender IN :genders
              AND p.basePrice <= :priceCeiling
              AND p.primaryColor IS NOT NULL
              AND p.textEmbedding IS NOT NULL
              AND p.retiredAt IS NULL
            """)
    List<UUID> findEligibleIds(@Param("role") GarmentRole role, @Param("genders") Collection<String> genders,
                               @Param("priceCeiling") BigDecimal priceCeiling);

    @Query(value = """
            SELECT p.* FROM products p
            WHERE p.garment_role = :role
              AND p.gender IN (:genders)
              AND p.base_price <= :priceCeiling
              AND p.text_embedding IS NOT NULL
              AND p.primary_color IS NOT NULL
              AND p.retired_at IS NULL
            """ + NEAREST_TO_REFERENCE, nativeQuery = true)
    List<Product> findNearestByRole(@Param("role") String role,
                                    @Param("genders") Collection<String> genders,
                                    @Param("priceCeiling") BigDecimal priceCeiling,
                                    @Param("reference") String reference,
                                    @Param("limit") int limit);

    @Query(value = """
            SELECT p.* FROM products p
            WHERE p.garment_role = :role
              AND p.gender IN (:genders)
              AND p.base_price <= :priceCeiling
              AND p.occasion = :occasion
              AND p.text_embedding IS NOT NULL
              AND p.primary_color IS NOT NULL
              AND p.retired_at IS NULL
            """ + NEAREST_TO_REFERENCE, nativeQuery = true)
    List<Product> findNearestByRoleAndOccasion(@Param("role") String role,
                                               @Param("genders") Collection<String> genders,
                                               @Param("priceCeiling") BigDecimal priceCeiling,
                                               @Param("occasion") String occasion,
                                               @Param("reference") String reference,
                                               @Param("limit") int limit);

    @Query(value = """
            SELECT p.* FROM products p
            WHERE p.article_type = :articleType
              AND p.gender IN (:genders)
              AND p.base_price <= :priceCeiling
              AND p.id <> :excludedProductId
              AND p.text_embedding IS NOT NULL
              AND p.primary_color IS NOT NULL
              AND p.retired_at IS NULL
            """ + NEAREST_TO_REFERENCE, nativeQuery = true)
    List<Product> findNearestOfArticleType(@Param("articleType") String articleType,
                                           @Param("genders") Collection<String> genders,
                                           @Param("priceCeiling") BigDecimal priceCeiling,
                                           @Param("excludedProductId") UUID excludedProductId,
                                           @Param("reference") String reference,
                                           @Param("limit") int limit);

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
                   count(*) FILTER (WHERE description IS NOT NULL AND retired_at IS NULL
                                    AND garment_role IS NOT NULL) AS "wearProfilable",
                   count(*) FILTER (WHERE description IS NOT NULL AND retired_at IS NULL
                                    AND garment_role IS NOT NULL AND wear_profiled_at IS NOT NULL) AS "wearProfiled"
            FROM products
            """, nativeQuery = true)
    ProductCounts countProductStates();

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
                                          @Param("reprofile") boolean reprofile,
                                          @Param("cutoff") LocalDateTime cutoff);

    @Query(value = "SELECT count(*) FROM products p " + WEAR_PROFILE_SCOPE, nativeQuery = true)
    long countWearProfilable(@Param("reprofile") boolean reprofile, @Param("cutoff") LocalDateTime cutoff);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(value = """
            UPDATE products
            SET warmth = CAST(:warmth AS text), formality_level = CAST(:formalityLevel AS text),
                tradition = CAST(:tradition AS text), pattern_level = CAST(:patternLevel AS text),
                layer_type = CAST(:layerType AS text), garment_length = CAST(:garmentLength AS text),
                wear_profile_meta = CAST(:meta AS jsonb), wear_profiled_at = :profiledAt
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
