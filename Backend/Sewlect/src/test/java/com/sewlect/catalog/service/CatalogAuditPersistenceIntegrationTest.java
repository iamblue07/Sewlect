package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.RankedOption;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CatalogAuditPersistenceService.class, CatalogAuditJsonCodec.class,
        CatalogAuditPersistenceIntegrationTest.Beans.class})
class CatalogAuditPersistenceIntegrationTest extends AbstractPostgresIntegrationTest {

    @TestConfiguration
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

    @Autowired
    private CatalogAuditPersistenceService persistenceService;

    @Autowired
    private CatalogAuditRepository catalogAuditRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private AdminJobRepository adminJobRepository;

    @Autowired
    private CatalogAuditJsonCodec codec;

    @Autowired
    private EntityManager entityManager;

    private UUID jobId;
    private Product product;
    private final AuditRunSettings settings = new AuditRunSettings("typesafe/jev-1.14.0",
            Map.of(AuditCheck.SINGLE_ITEM, 0.3), Map.of());

    @BeforeEach
    void setUp() {
        jobId = adminJobRepository.saveAndFlush(AdminJob.builder()
                .type("CATALOG_AUDIT").conflictGroup("CATALOG_AUDIT").status(AdminJobStatus.RUNNING)
                .parameters("{}").total(1).attempt(1).recentErrors("[]").summary("{}")
                .build()).getId();
        product = productRepository.save(Product.builder().externalId(UUID.randomUUID().toString())
                .articleType("Shirts").description("A shirt").build());
    }

    @Test
    void record_storesTheThresholdsUsedForEveryCheckScoresAndSuggestions() {
        CatalogAudit audit = persistenceService.record(jobId, product.getId(), settings, fixOutcome());
        entityManager.flush();
        entityManager.clear();

        CatalogAudit stored = catalogAuditRepository.findWithProductById(audit.getId()).orElseThrow();
        assertThat(stored.getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(stored.getVerdict()).isEqualTo(AuditVerdict.FIX);
        assertThat(stored.getJobId()).isEqualTo(jobId);
        assertThat(stored.getScore()).isEqualByComparingTo("0.2000");
        assertThat(codec.decodeChecks(stored.getThresholds()))
                .hasSize(AuditCheck.values().length)
                .containsEntry(AuditCheck.SINGLE_ITEM, 0.3)
                .containsEntry(AuditCheck.ARTICLE_TYPE, AuditCheck.DEFAULT_THRESHOLD);
        assertThat(codec.decodeSuggestions(stored.getSuggestions())).singleElement()
                .satisfies(suggestion -> assertThat(suggestion.suggested()).isEqualTo("Tshirts"));
    }

    @Test
    void record_okVerdictIsStoredDismissedWithoutAReviewer() {
        AuditOutcome ok = new AuditOutcome(Map.of(AuditCheck.SINGLE_ITEM, 0.9), List.of(), AuditVerdict.OK,
                new BigDecimal("0.9000"), 10, 0);

        CatalogAudit audit = persistenceService.record(jobId, product.getId(), settings, ok);

        assertThat(audit.getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(audit.getReviewedBy()).isNull();
    }

    @Test
    void record_aNewAuditSupersedesTheProductsOpenOne() {
        CatalogAudit older = persistenceService.record(jobId, product.getId(), settings, fixOutcome());
        entityManager.flush();

        CatalogAudit newer = persistenceService.record(jobId, product.getId(), settings, fixOutcome());
        entityManager.flush();
        entityManager.clear();

        assertThat(catalogAuditRepository.findById(older.getId()).orElseThrow().getReviewStatus())
                .isEqualTo(AuditReviewStatus.SUPERSEDED);
        assertThat(catalogAuditRepository.findById(newer.getId()).orElseThrow().getReviewStatus())
                .isEqualTo(AuditReviewStatus.OPEN);
        assertThat(productRepository.countAuditable(false, new UUID(0, 0))).isZero();
    }

    private AuditOutcome fixOutcome() {
        AuditSuggestion suggestion = new AuditSuggestion(AuditAttribute.ARTICLE_TYPE, "Shirts", "Tshirts", 0.9, 0.05,
                List.of(new RankedOption("Tshirts", 0.9), new RankedOption("Shirts", 0.05)));
        return new AuditOutcome(Map.of(AuditCheck.SINGLE_ITEM, 0.95, AuditCheck.ARTICLE_TYPE, 0.2), List.of(suggestion),
                AuditVerdict.FIX, new BigDecimal("0.2000"), 900, 0);
    }
}
