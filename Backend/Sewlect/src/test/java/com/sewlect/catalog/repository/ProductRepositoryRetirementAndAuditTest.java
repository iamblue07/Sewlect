package com.sewlect.catalog.repository;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.persistence.util.VectorLiteralFormatter;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.jspecify.annotations.Nullable;
import org.hibernate.query.NativeQuery;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.domain.Limit;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.tuple;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class})
class ProductRepositoryRetirementAndAuditTest extends AbstractPostgresIntegrationTest {

    private static final Set<String> MEN = Set.of("Men");
    private static final BigDecimal CEILING = new BigDecimal("100.00");
    private static final UUID NO_JOB = new UUID(0, 0);

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private EntityManager entityManager;

    @Test
    void findEligibleIds_excludesRetiredProducts() {
        Product live = persist("Tshirts", GarmentRole.TOP, false);
        persist("Tshirts", GarmentRole.TOP, true);
        flushAndClear();

        assertThat(productRepository.findEligibleIds(GarmentRole.TOP, MEN, CEILING)).containsExactly(live.getId());
    }

    @Test
    void findNearestByRole_excludesRetiredProducts() {
        Product live = persist("Tshirts", GarmentRole.TOP, false);
        persist("Tshirts", GarmentRole.TOP, true);
        flushAndClear();

        assertThat(productRepository.findNearestByRole(GarmentRole.TOP.name(), MEN, CEILING, reference(), 10))
                .extracting(Product::getId).containsExactly(live.getId());
    }

    @Test
    void findNearestByRoleAndOccasion_excludesRetiredProducts() {
        Product live = persist("Tshirts", GarmentRole.TOP, false);
        persist("Tshirts", GarmentRole.TOP, true);
        flushAndClear();

        assertThat(productRepository.findNearestByRoleAndOccasion(GarmentRole.TOP.name(), MEN, CEILING, "casual",
                reference(), 10)).extracting(Product::getId).containsExactly(live.getId());
    }

    @Test
    void findNearestOfArticleType_excludesRetiredProducts() {
        Product live = persist("Scarves", GarmentRole.ACCESSORY, false);
        persist("Scarves", GarmentRole.ACCESSORY, true);
        flushAndClear();

        assertThat(productRepository.findNearestOfArticleType("Scarves", MEN, CEILING, UUID.randomUUID(),
                reference(), 10)).extracting(Product::getId).containsExactly(live.getId());
    }

    @Test
    void findAuditableAfter_skipsRetiredUndescribedAndAlreadyAuditedProductsInIdOrder() {
        Product first = persist("Tshirts", GarmentRole.TOP, false);
        Product second = persist("Shirts", GarmentRole.TOP, false);
        Product audited = persist("Shirts", GarmentRole.TOP, false);
        persist("Shirts", GarmentRole.TOP, true);
        productRepository.save(Product.builder().externalId(UUID.randomUUID().toString()).build());
        flushAndClear();
        insertAudit(audited, "OPEN", null, null, "2026-12-01 10:00");

        List<UUID> firstPage = productRepository.findAuditableAfter(NO_JOB, 10, false, NO_JOB).stream()
                .map(Product::getId).toList();
        assertThat(firstPage).containsExactlyInAnyOrder(first.getId(), second.getId());
        assertThat(productRepository.findAuditableAfter(firstPage.getFirst(), 10, false, NO_JOB))
                .extracting(Product::getId).containsExactly(firstPage.getLast());
        assertThat(productRepository.countAuditable(false, NO_JOB)).isEqualTo(2);
    }

    @Test
    void findAuditableAfter_reaudit_takesUnauditedLatestOpenAndAutomaticOkButNeverAHumanDecision() {
        UUID admin = insertUser();
        UUID earlierJob = insertJob();
        UUID currentJob = insertJob();
        Product unaudited = persist("Tshirts", GarmentRole.TOP, false);
        Product latestOpen = persist("Shirts", GarmentRole.TOP, false);
        Product automaticOk = persist("Shirts", GarmentRole.TOP, false);
        Product applied = persist("Shirts", GarmentRole.TOP, false);
        Product retiredByReview = persist("Shirts", GarmentRole.TOP, false);
        Product dismissedByAdmin = persist("Shirts", GarmentRole.TOP, false);
        Product openThenApplied = persist("Shirts", GarmentRole.TOP, false);
        Product appliedThenOpen = persist("Shirts", GarmentRole.TOP, false);
        Product doneByThisJob = persist("Shirts", GarmentRole.TOP, false);
        Product retired = persist("Shirts", GarmentRole.TOP, true);
        flushAndClear();
        insertAudit(latestOpen, "OPEN", null, earlierJob, "2026-12-01 10:00");
        insertAudit(automaticOk, "DISMISSED", null, earlierJob, "2026-12-01 10:00");
        insertAudit(applied, "APPLIED", admin, earlierJob, "2026-12-01 10:00");
        insertAudit(retiredByReview, "RETIRED", admin, earlierJob, "2026-12-01 10:00");
        insertAudit(dismissedByAdmin, "DISMISSED", admin, earlierJob, "2026-12-01 10:00");
        insertAudit(openThenApplied, "SUPERSEDED", null, null, "2026-11-01 10:00");
        insertAudit(openThenApplied, "APPLIED", admin, earlierJob, "2026-12-01 10:00");
        insertAudit(appliedThenOpen, "APPLIED", admin, null, "2026-11-01 10:00");
        insertAudit(appliedThenOpen, "OPEN", null, earlierJob, "2026-12-01 10:00");
        insertAudit(doneByThisJob, "SUPERSEDED", null, earlierJob, "2026-11-01 10:00");
        insertAudit(doneByThisJob, "OPEN", null, currentJob, "2026-12-01 10:00");
        insertAudit(retired, "OPEN", null, earlierJob, "2026-12-01 10:00");

        List<UUID> scope = productRepository.findAuditableAfter(NO_JOB, 100, true, currentJob).stream()
                .map(Product::getId).toList();

        assertThat(scope).containsExactlyInAnyOrder(unaudited.getId(), latestOpen.getId(), automaticOk.getId(),
                appliedThenOpen.getId());
        assertThat(productRepository.countAuditable(true, currentJob)).isEqualTo(scope.size());
        assertThat(productRepository.countAuditable(true, NO_JOB)).isEqualTo(scope.size() + 1);
        assertThat(productRepository.findAuditableAfter(NO_JOB, 100, false, currentJob))
                .extracting(Product::getId).containsExactly(unaudited.getId());
        assertThat(productRepository.countAuditable(false, currentJob)).isEqualTo(1);
    }

    @Test
    void countProductStates_countsEveryStateInOneScan() {
        persist("Tshirts", GarmentRole.TOP, false);
        persist("Shirts", GarmentRole.TOP, true);
        productRepository.save(Product.builder().externalId(UUID.randomUUID().toString()).description("Unembedded")
                .build());
        productRepository.save(Product.builder().externalId(UUID.randomUUID().toString()).build());
        flushAndClear();

        ProductRepository.ProductCounts counts = productRepository.countProductStates();

        assertThat(counts.getProducts()).isEqualTo(4);
        assertThat(counts.getEnriched()).isEqualTo(3);
        assertThat(counts.getEmbedded()).isEqualTo(2);
        assertThat(counts.getMissing()).isEqualTo(1);
        assertThat(counts.getRetired()).isEqualTo(1);
        assertThat(counts.getAuditable()).isEqualTo(1);
        assertThat(counts.getAudited()).isZero();
    }

    @Test
    void countProductStates_auditedCountsOnlyDescribedLiveProductsCarryingTheMarker() {
        Product audited = persist("Tshirts", GarmentRole.TOP, false);
        persist("Shirts", GarmentRole.TOP, false);
        Product auditedThenRetired = persist("Shirts", GarmentRole.TOP, false);
        flushAndClear();
        insertAudit(audited, "OPEN", null, null, "2026-12-01 10:00");
        insertAudit(auditedThenRetired, "RETIRED", null, null, "2026-12-01 10:00");
        entityManager.createNativeQuery("UPDATE products SET retired_at = now() WHERE id = :id")
                .setParameter("id", auditedThenRetired.getId())
                .executeUpdate();

        ProductRepository.ProductCounts counts = productRepository.countProductStates();

        assertThat(counts.getAuditable()).isEqualTo(2);
        assertThat(counts.getAudited()).isEqualTo(1);
    }

    @Test
    void findAuditableAfter_followsTheMarkerNotTheAuditRows() {
        Product markedWithoutRows = persist("Tshirts", GarmentRole.TOP, false);
        Product rowsWithoutMarker = persist("Shirts", GarmentRole.TOP, false);
        flushAndClear();
        productRepository.markAudited(markedWithoutRows.getId(), LocalDateTime.of(2026, 12, 7, 9, 0));
        entityManager.createNativeQuery("""
                        INSERT INTO catalog_audits (id, product_id, classifier_model, thresholds, scores,
                            suggestions, score, verdict, review_status, created_at)
                        VALUES (gen_random_uuid(), :productId, 'nace-ai/drex-max-v2', '{}', '{}', '[]', 0.9, 'OK',
                            'DISMISSED', now())
                        """)
                .setParameter("productId", rowsWithoutMarker.getId())
                .executeUpdate();

        assertThat(productRepository.findAuditableAfter(NO_JOB, 10, false, NO_JOB))
                .extracting(Product::getId).containsExactly(rowsWithoutMarker.getId());
        assertThat(productRepository.countAuditable(false, NO_JOB)).isEqualTo(1);
    }

    @Test
    void auditScope_aProductWithoutARoleIsInNeitherScopeNorTheCounts() {
        Product withRole = persist("Shirts", GarmentRole.TOP, false);
        Product withoutRole = persist("Bra", null, false);
        flushAndClear();

        assertThat(productRepository.findAuditableAfter(NO_JOB, 10, false, NO_JOB))
                .extracting(Product::getId).containsExactly(withRole.getId());
        assertThat(productRepository.findAuditableAfter(NO_JOB, 10, true, NO_JOB))
                .extracting(Product::getId).containsExactly(withRole.getId());
        assertThat(productRepository.countAuditable(false, NO_JOB)).isEqualTo(1);
        assertThat(productRepository.countAuditable(true, NO_JOB)).isEqualTo(1);
        assertThat(productRepository.countProductStates().getAuditable()).isEqualTo(1);

        insertAudit(withRole, "OPEN", null, null, "2026-12-07 10:00");
        insertAudit(withoutRole, "OPEN", null, null, "2026-12-07 10:00");

        assertThat(productRepository.countAuditable(false, NO_JOB)).isZero();
        assertThat(productRepository.countProductStates().getAudited()).isEqualTo(1);
        assertThat(productRepository.countProductStates().getAuditable()).isEqualTo(1);
    }

    @Test
    void reaudit_ignoresRoleLessProductsWhoseLatestFindingIsAnAutomaticOk() {
        Product withRole = persist("Shirts", GarmentRole.TOP, false);
        Product withoutRole = persist("Nightdress", null, false);
        flushAndClear();
        insertAudit(withRole, "DISMISSED", null, null, "2026-12-07 10:00");
        insertAudit(withoutRole, "DISMISSED", null, null, "2026-12-07 10:00");

        assertThat(productRepository.findAuditableAfter(NO_JOB, 10, true, NO_JOB))
                .extracting(Product::getId).containsExactly(withRole.getId());
        assertThat(productRepository.countAuditable(true, NO_JOB)).isEqualTo(1);
    }

    @Test
    void auditPendingScope_canUseThePartialIndexWithTheRoleInItsPredicate() {
        persist("Shirts", GarmentRole.TOP, false);
        flushAndClear();
        entityManager.createNativeQuery("SET LOCAL enable_seqscan = off").executeUpdate();

        @SuppressWarnings("unchecked")
        List<String> plan = entityManager.createNativeQuery("EXPLAIN SELECT p.* FROM products p "
                        + ProductRepository.AUDIT_PENDING_SCOPE
                        + " AND p.id > '00000000-0000-0000-0000-000000000000' ORDER BY p.id LIMIT 100")
                .getResultList();

        assertThat(String.join("\n", plan)).contains("idx_products_audit_pending");
    }

    @Test
    void frequencies_countRetiredProductsAndSortMostFrequentFirst() {
        persist("Shirts", GarmentRole.TOP, false);
        persist("Shirts", GarmentRole.TOP, true);
        persist("Tshirts", GarmentRole.TOP, false);
        flushAndClear();

        assertThat(productRepository.findArticleTypeFrequencies())
                .extracting(ProductRepository.ValueFrequency::getTerm, ProductRepository.ValueFrequency::getFrequency)
                .containsExactly(tuple("Shirts", 2L),
                        tuple("Tshirts", 1L));
    }

    @Test
    void findCategoryPairings_returnsTheMostCommonPairingFirst() {
        persistWithCategories("Tshirts", "Apparel", "Topwear");
        persistWithCategories("Tshirts", "Apparel", "Topwear");
        persistWithCategories("Tshirts", "Apparel", "Innerwear");
        flushAndClear();

        List<ProductRepository.CategoryPairing> pairings = productRepository.findCategoryPairings("Tshirts", Limit.of(1));

        assertThat(pairings).singleElement().satisfies(pairing -> {
            assertThat(pairing.getMasterCategory()).isEqualTo("Apparel");
            assertThat(pairing.getSubCategory()).isEqualTo("Topwear");
        });
    }

    private Product persist(String articleType, @Nullable GarmentRole role, boolean retired) {
        return productRepository.save(Product.builder()
                .externalId(UUID.randomUUID().toString())
                .articleType(articleType)
                .garmentRole(role)
                .gender("Men")
                .basePrice(new BigDecimal("50.00"))
                .occasion("casual")
                .primaryColor("black")
                .description("A " + articleType)
                .textEmbedding(embedding())
                .retiredAt(retired ? LocalDateTime.of(2026, 12, 6, 10, 0) : null)
                .build());
    }

    private void persistWithCategories(String articleType, String master, String sub) {
        productRepository.save(Product.builder()
                .externalId(UUID.randomUUID().toString())
                .articleType(articleType)
                .masterCategory(master)
                .subCategory(sub)
                .build());
    }

    private void insertAudit(Product product, String status, @Nullable UUID reviewedBy, @Nullable UUID jobId,
                             String createdAt) {
        entityManager.createNativeQuery("""
                        INSERT INTO catalog_audits (id, job_id, product_id, classifier_model, thresholds, scores,
                            suggestions, score, verdict, review_status, reviewed_by, created_at, updated_at)
                        VALUES (gen_random_uuid(), :jobId, :productId, 'nace-ai/drex-max-v2', '{}', '{}', '[]', 0.9, 'OK', :status,
                            :reviewedBy, CAST(:createdAt AS timestamp), now())
                        """)
                .unwrap(NativeQuery.class)
                .setParameter("jobId", jobId, UUID.class)
                .setParameter("productId", product.getId())
                .setParameter("status", status)
                .setParameter("reviewedBy", reviewedBy, UUID.class)
                .setParameter("createdAt", createdAt)
                .executeUpdate();
        entityManager.createNativeQuery("""
                        UPDATE products SET audited_at = GREATEST(audited_at, CAST(:createdAt AS timestamp))
                        WHERE id = :productId
                        """)
                .setParameter("productId", product.getId())
                .setParameter("createdAt", createdAt)
                .executeUpdate();
    }

    private UUID insertJob() {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO admin_jobs (id, type, conflict_group, status, parameters, total, created_at)
                        VALUES (:id, 'CATALOG_AUDIT', 'CATALOG_AUDIT', 'SUCCEEDED', '{}', 0, now())
                        """)
                .setParameter("id", id)
                .executeUpdate();
        return id;
    }

    private UUID insertUser() {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO users (id, email, password_hash, role, created_at)
                        VALUES (:id, :email, 'hash', 'ADMIN', now())
                        """)
                .setParameter("id", id)
                .setParameter("email", id + "@sewlect.test")
                .executeUpdate();
        return id;
    }

    private void flushAndClear() {
        entityManager.flush();
        entityManager.clear();
    }

    private String reference() {
        return VectorLiteralFormatter.format(embedding());
    }

    private float[] embedding() {
        float[] embedding = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        embedding[0] = 1f;
        return embedding;
    }
}
