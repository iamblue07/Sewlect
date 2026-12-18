package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.CatalogAuditResponseAssembler;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.repository.AdminJobRepository;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;

@DataJpaTest
@Import({JpaAuditingConfig.class, CatalogAuditPersistenceService.class, CatalogAuditJsonCodec.class,
        CatalogAuditReviewService.class, ProductAttributeEditor.class, GarmentRoleResolver.class, AuditAttributePins.class, PinnedAttributeValues.class,
        ProductRetirementService.class, CatalogAuditResponseAssembler.class,
        CatalogAuditMarkerIntegrationTest.Beans.class})
class CatalogAuditMarkerIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final UUID NO_JOB = new UUID(0, 0);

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
    private ProductRepository productRepository;

    @Autowired
    private AdminJobRepository adminJobRepository;

    @Autowired
    private EntityManager entityManager;

    private final AuditRunSettings settings = new AuditRunSettings("nace-ai/drex-max-v2", Map.of(), Map.of());
    private UUID jobId;
    private UUID adminId;
    private Product product;

    @BeforeEach
    void setUp() {
        jobId = adminJobRepository.saveAndFlush(AdminJob.builder()
                .type("CATALOG_AUDIT").conflictGroup("CATALOG_AUDIT").status(AdminJobStatus.RUNNING)
                .parameters("{}").total(1).attempt(1).recentErrors("[]").summary("{}")
                .build()).getId();
        adminId = insertAdmin();
        product = productRepository.saveAndFlush(Product.builder().externalId(UUID.randomUUID().toString())
                .articleType("Shirts").garmentRole(GarmentRole.TOP).baseColour("Navy Blue").description("A navy shirt")
                .build());
        when(vocabularyQueryService.contains(any(AuditAttribute.class), anyString())).thenReturn(true);
    }

    @Test
    void record_setsTheMarkerAndTakesTheProductOutOfTheFirstTimeScope() {
        assertThat(productRepository.countAuditable(false, NO_JOB)).isEqualTo(1);

        persistenceService.record(jobId, product.getId(), settings, outcome(AuditVerdict.FIX));
        flushAndClear();

        assertThat(auditedAt()).isNotNull();
        assertThat(productRepository.countAuditable(false, NO_JOB)).isZero();
        assertThat(productRepository.countAuditable(true, NO_JOB)).isEqualTo(1);
        assertThat(productRepository.countProductStates().getAudited()).isEqualTo(1);
        assertThat(productRepository.countProductStates().getAuditable()).isEqualTo(1);
    }

    @Test
    void record_aReauditMovesTheMarkerForward() {
        persistenceService.record(jobId, product.getId(), settings, outcome(AuditVerdict.FIX));
        flushAndClear();
        setAuditedAt(LocalDateTime.of(2026, 12, 1, 10, 0));

        persistenceService.record(jobId, product.getId(), settings, outcome(AuditVerdict.OK));
        flushAndClear();

        assertThat(auditedAt()).isAfter(LocalDateTime.of(2026, 12, 1, 10, 0));
    }

    @Test
    void reviewActions_neverClearTheMarker() {
        CatalogAudit fix = persistenceService.record(jobId, product.getId(), settings, outcome(AuditVerdict.FIX));
        flushAndClear();
        LocalDateTime marker = auditedAt();

        reviewService.apply(fix.getId(), Map.of(AuditAttribute.BASE_COLOUR, "Black"), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);

        reviewService.revert(fix.getId(), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);

        reviewService.dismiss(fix.getId(), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);

        reviewService.reopen(fix.getId(), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);

        reviewService.retire(fix.getId(), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);

        reviewService.reopen(fix.getId(), adminId);
        flushAndClear();
        assertThat(auditedAt()).isEqualTo(marker);
        assertThat(productRepository.findById(product.getId()).orElseThrow().isRetired()).isFalse();
    }

    private AuditOutcome outcome(AuditVerdict verdict) {
        return new AuditOutcome(Map.of(AuditCheck.SINGLE_ITEM, 0.9), List.of(), verdict, new BigDecimal("0.4000"),
                100, 0);
    }

    private LocalDateTime auditedAt() {
        Object value = entityManager.createNativeQuery("SELECT audited_at FROM products WHERE id = :id")
                .setParameter("id", product.getId())
                .getSingleResult();
        if (value == null) {
            return null;
        }
        return value instanceof Timestamp timestamp ? timestamp.toLocalDateTime() : (LocalDateTime) value;
    }

    private void setAuditedAt(LocalDateTime value) {
        entityManager.createNativeQuery("UPDATE products SET audited_at = :value WHERE id = :id")
                .setParameter("value", value)
                .setParameter("id", product.getId())
                .executeUpdate();
    }

    private UUID insertAdmin() {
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
