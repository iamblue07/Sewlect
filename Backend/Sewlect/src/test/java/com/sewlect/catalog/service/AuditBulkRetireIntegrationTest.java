package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.pipeline.AuditBulkRetireJobHandler;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.CatalogAuditResponseAssembler;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.support.ChunkedJobRunner;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.RecordingJobContext;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, ChunkedJobRunner.class, CatalogAuditPersistenceService.class, CatalogAuditJsonCodec.class,
        CatalogAuditReviewService.class, ProductAttributeEditor.class, GarmentRoleResolver.class, AuditAttributePins.class, PinnedAttributeValues.class,
        ProductRetirementService.class, CatalogAuditResponseAssembler.class, AuditBulkRetireJobHandler.class,
        AuditBulkRetireIntegrationTest.Beans.class})
class AuditBulkRetireIntegrationTest extends AbstractPostgresIntegrationTest {

    @TestConfiguration
    @EnableConfigurationProperties(AdminJobProperties.class)
    static class Beans {

        @Bean
        Clock clock() {
            return Clock.systemUTC();
        }

        @Bean
        JsonMapper jsonMapper() {
            return JsonMapper.builder().build();
        }
    }

    @MockitoBean
    private CatalogVocabularyQueryService vocabularyQueryService;

    @MockitoBean
    private ProductChangeNotifier productChangeNotifier;

    @MockitoBean
    private SecurityEventLogger securityEventLogger;

    @Autowired
    private CatalogAuditPersistenceService persistenceService;

    @Autowired
    private CatalogAuditReviewService reviewService;

    @Autowired
    private AuditBulkRetireJobHandler handler;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private CatalogAuditRepository catalogAuditRepository;

    @Autowired
    private EntityManager entityManager;

    private final AuditRunSettings settings = new AuditRunSettings("nace-ai/drex-max-v2", Map.of(), Map.of());
    private UUID adminId;

    @BeforeEach
    void setUp() {
        adminId = insertUser();
    }

    @Test
    void previewAndJob_pickTheSameCandidatesOldestFirstWithTheBoundaryIncluded() {
        CatalogAudit newest = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 3);
        CatalogAudit atTheMaximum = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.2,
                AuditCheck.NAME, 0.9), 1);
        CatalogAudit oldest = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.1), 0);
        audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.2001), 2);
        audit(AuditVerdict.RETIRE, Map.of(AuditCheck.NAME, 0.01), 2);
        audit(AuditVerdict.FIX, Map.of(AuditCheck.SINGLE_ITEM, 0.9, AuditCheck.USAGE, 0.1), 2);
        CatalogAudit dismissed = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.01), 2);
        reviewService.dismiss(dismissed.getId(), adminId);
        flushAndClear();

        List<UUID> candidates = reviewService.findBulkRetireCandidates(0.2);

        assertThat(candidates).containsExactly(oldest.getId(), atTheMaximum.getId(), newest.getId());
        assertThat(reviewService.bulkRetirePreview(0.2).audits()).isEqualTo(3);
        assertThat(handler.total(parameters(0.2))).isEqualTo(3);
    }

    @Test
    void run_retiresTheCandidatesAndClosesTheirFindings() {
        CatalogAudit first = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 0);
        CatalogAudit second = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.1), 1);
        flushAndClear();
        RecordingJobContext context = new RecordingJobContext(parameters(0.2), 2).withStartedBy(adminId);

        handler.run(context);
        flushAndClear();

        assertThat(context.summary()).containsEntry(AuditBulkRetireJobHandler.RETIRED, 2L);
        assertThat(context.processed()).isEqualTo(2);
        for (CatalogAudit audit : List.of(first, second)) {
            CatalogAudit stored = catalogAuditRepository.findWithProductById(audit.getId()).orElseThrow();
            assertThat(stored.getReviewStatus()).isEqualTo(AuditReviewStatus.RETIRED);
            assertThat(stored.getReviewedBy()).isEqualTo(context.startedBy());
            assertThat(stored.getProduct().isRetired()).isTrue();
        }
        assertThat(reviewService.findBulkRetireCandidates(0.2)).isEmpty();
    }

    @Test
    void aFindingClosedByHandAfterTheListing_isSkipped() {
        CatalogAudit dismissedMeanwhile = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 0);
        CatalogAudit retiredMeanwhile = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 1);
        flushAndClear();
        List<UUID> candidates = reviewService.findBulkRetireCandidates(0.2);
        reviewService.dismiss(dismissedMeanwhile.getId(), adminId);
        reviewService.retire(retiredMeanwhile.getId(), adminId);
        flushAndClear();

        assertThat(candidates).containsExactly(dismissedMeanwhile.getId(), retiredMeanwhile.getId());
        assertThat(reviewService.retireIfStillCandidate(dismissedMeanwhile.getId(), 0.2, adminId)).isFalse();
        assertThat(reviewService.retireIfStillCandidate(retiredMeanwhile.getId(), 0.2, adminId)).isFalse();
        flushAndClear();

        assertThat(catalogAuditRepository.findById(dismissedMeanwhile.getId()).orElseThrow().getReviewStatus())
                .isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(productRepository.findById(dismissedMeanwhile.getProduct().getId()).orElseThrow().isRetired())
                .isFalse();
    }

    @Test
    void anAlreadyRetiredProduct_justClosesItsFinding() {
        CatalogAudit audit = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 0);
        UUID otherAdmin = insertUser();
        LocalDateTime retiredAt = LocalDateTime.of(2026, 12, 1, 8, 0);
        entityManager.createNativeQuery("UPDATE products SET retired_at = :at, retired_by = :by WHERE id = :id")
                .setParameter("at", retiredAt)
                .setParameter("by", otherAdmin)
                .setParameter("id", audit.getProduct().getId())
                .executeUpdate();
        flushAndClear();

        assertThat(reviewService.retireIfStillCandidate(audit.getId(), 0.2, adminId)).isTrue();
        flushAndClear();

        Product product = productRepository.findById(audit.getProduct().getId()).orElseThrow();
        assertThat(product.getRetiredBy()).isEqualTo(otherAdmin);
        assertThat(product.getRetiredAt()).isEqualTo(retiredAt);
        assertThat(catalogAuditRepository.findById(audit.getId()).orElseThrow().getReviewStatus())
                .isEqualTo(AuditReviewStatus.RETIRED);
    }

    @Test
    void aRetiredFinding_canStillBeReopenedToRestoreItsProduct() {
        CatalogAudit audit = audit(AuditVerdict.RETIRE, Map.of(AuditCheck.SINGLE_ITEM, 0.05), 0);
        flushAndClear();
        reviewService.retireIfStillCandidate(audit.getId(), 0.2, adminId);
        flushAndClear();

        reviewService.reopen(audit.getId(), adminId);
        flushAndClear();

        assertThat(productRepository.findById(audit.getProduct().getId()).orElseThrow().isRetired()).isFalse();
        assertThat(catalogAuditRepository.findById(audit.getId()).orElseThrow().getReviewStatus())
                .isEqualTo(AuditReviewStatus.OPEN);
    }

    private CatalogAudit audit(AuditVerdict verdict, Map<AuditCheck, Double> scores, int minutesAfterNine) {
        Product product = productRepository.saveAndFlush(Product.builder().externalId(UUID.randomUUID().toString())
                .articleType("Tops").garmentRole(GarmentRole.TOP).description("A lace camisole").build());
        CatalogAudit audit = persistenceService.record(null, product.getId(), settings,
                new AuditOutcome(scores, List.of(), verdict, new BigDecimal("0.1000"), 100, 0));
        entityManager.createNativeQuery("UPDATE catalog_audits SET created_at = :at WHERE id = :id")
                .setParameter("at", LocalDateTime.of(2026, 12, 7, 9, minutesAfterNine))
                .setParameter("id", audit.getId())
                .executeUpdate();
        return audit;
    }

    private static JobParameters parameters(double maxScore) {
        return new JobParameters(null, null, null, null, null, maxScore, null, null);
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
}
