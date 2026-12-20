package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.enums.FieldChangeSource;
import com.sewlect.catalog.pipeline.AuditPinRepairJobHandler;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.AuditVerdictResolver;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.support.ChunkedJobRunner;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.RecordingJobContext;
import jakarta.persistence.EntityManager;
import org.jspecify.annotations.Nullable;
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
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

@DataJpaTest
@Import({JpaAuditingConfig.class, ChunkedJobRunner.class, AuditPinRepairService.class, AuditPinRepairJobHandler.class,
        ProductAttributeEditor.class, GarmentRoleResolver.class, AuditAttributePins.class,
        PinnedAttributeValues.class, CatalogAuditJsonCodec.class, AuditVerdictResolver.class,
        AuditPinRepairIntegrationTest.Beans.class})
class AuditPinRepairIntegrationTest extends AbstractPostgresIntegrationTest {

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
    private ProductChangeNotifier productChangeNotifier;

    @Autowired
    private AuditPinRepairJobHandler handler;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private CatalogAuditRepository catalogAuditRepository;

    @Autowired
    private CatalogAuditJsonCodec codec;

    @Autowired
    private EntityManager entityManager;

    private UUID adminId;
    private Product kurtaWithTwoChanges;
    private Product kurtiWithOnlyTheUsageChange;
    private Product sareeFromTheDataset;
    private Product dupattaWithoutUsage;
    private Product retiredKurta;
    private Product casualShirt;
    private CatalogAudit appliedTwoChanges;
    private CatalogAudit appliedUsageOnly;
    private CatalogAudit appliedOnShirt;
    private CatalogAudit openFixWithColour;
    private CatalogAudit openFixUsageOnly;
    private CatalogAudit openReviewUsageOnly;
    private CatalogAudit openOnShirt;
    private CatalogAudit reviewLowUsageWithoutSuggestions;
    private CatalogAudit reviewSuggestingThePin;
    private CatalogAudit reviewLowUsageAndColour;
    private CatalogAudit reviewLowUsageAndColourWithoutSuggestions;
    private CatalogAudit reviewOnAnUnpinnedType;

    @BeforeEach
    void setUp() {
        adminId = insertUser();
        kurtaWithTwoChanges = product("Kurtas", "Casual", "Black", null);
        appliedTwoChanges = applied(kurtaWithTwoChanges, List.of(
                new FieldChange(CatalogField.USAGE, "Ethnic", "Casual", FieldChangeSource.SUGGESTED),
                new FieldChange(CatalogField.BASE_COLOUR, "Blue", "Black", FieldChangeSource.SUGGESTED)));
        kurtiWithOnlyTheUsageChange = product("Kurtis", "Casual", "White", null);
        appliedUsageOnly = applied(kurtiWithOnlyTheUsageChange, List.of(
                new FieldChange(CatalogField.USAGE, "Ethnic", "Casual", FieldChangeSource.MANUAL)));
        sareeFromTheDataset = product("Sarees", "Casual", "Red", null);
        dupattaWithoutUsage = product("Dupatta", null, "Red", null);
        retiredKurta = product("Kurtas", "Casual", "Blue", LocalDateTime.of(2026, 12, 1, 9, 0));
        casualShirt = product("Shirts", "Casual", "Blue", null);
        appliedOnShirt = applied(casualShirt, List.of(
                new FieldChange(CatalogField.USAGE, "Formal", "Casual", FieldChangeSource.SUGGESTED)));

        Product ethnicKurta = product("Kurtas", "Ethnic", "Blue", null);
        openFixWithColour = open(ethnicKurta, AuditVerdict.FIX, List.of(
                suggestion(AuditAttribute.USAGE, "Ethnic", "Casual"),
                suggestion(AuditAttribute.BASE_COLOUR, "Blue", "Navy Blue")));
        openFixUsageOnly = open(product("Nehru Jackets", "Ethnic", "Black", null), AuditVerdict.FIX, List.of(
                suggestion(AuditAttribute.USAGE, "Ethnic", "Formal")));
        openReviewUsageOnly = open(product("Kurta Sets", "Ethnic", "Black", null), AuditVerdict.REVIEW, List.of(
                suggestion(AuditAttribute.USAGE, "Ethnic", "Party")));
        openOnShirt = open(product("Shirts", "Casual", "Blue", null), AuditVerdict.FIX, List.of(
                suggestion(AuditAttribute.USAGE, "Casual", "Formal")));

        reviewLowUsageWithoutSuggestions = openReview(product("Kurtas", "Ethnic", "Green", null),
                Map.of(AuditCheck.USAGE, 0.1), List.of());
        reviewSuggestingThePin = openReview(product("Kurtis", "Ethnic", "Green", null),
                Map.of(AuditCheck.USAGE, 0.2), List.of(suggestion(AuditAttribute.USAGE, "Ethnic", "Ethnic")));
        reviewLowUsageAndColour = openReview(product("Sarees", "Ethnic", "Green", null),
                Map.of(AuditCheck.USAGE, 0.1, AuditCheck.BASE_COLOUR, 0.2),
                List.of(suggestion(AuditAttribute.USAGE, "Ethnic", "Party")));
        reviewLowUsageAndColourWithoutSuggestions = openReview(product("Kurtas", "Ethnic", "Grey", null),
                Map.of(AuditCheck.USAGE, 0.1, AuditCheck.BASE_COLOUR, 0.2), List.of());
        reviewOnAnUnpinnedType = openReview(product("Tshirts", "Casual", "Grey", null),
                Map.of(AuditCheck.USAGE, 0.1), List.of());
        flushAndClear();
    }

    @Test
    void total_countsTheProductsToRestoreAndTheOpenRowsToRepair() {
        assertThat(handler.total(parameters(false))).isEqualTo(4 + 6);
    }

    @Test
    void aReviewRowIsLowOnlyWhenItsScoreIsBelowItsOwnThreshold() {
        CatalogAudit atTheThreshold = openReview(product("Kurtas", "Ethnic", "White", null),
                Map.of(AuditCheck.USAGE, 0.5), List.of());
        CatalogAudit belowARaisedThreshold = catalogAuditRepository.saveAndFlush(
                base(product("Kurtas", "Ethnic", "Pink", null), AuditVerdict.REVIEW, List.of())
                        .thresholds(codec.encodeChecks(Map.of(AuditCheck.USAGE, 0.9)))
                        .scores(codec.encodeChecks(Map.of(AuditCheck.USAGE, 0.6)))
                        .reviewStatus(AuditReviewStatus.OPEN)
                        .build());
        CatalogAudit lowUnderTheDefault = catalogAuditRepository.saveAndFlush(
                base(product("Kurtas", "Ethnic", "Teal", null), AuditVerdict.REVIEW, List.of())
                        .thresholds(codec.encodeChecks(Map.of()))
                        .scores(codec.encodeChecks(Map.of(AuditCheck.USAGE, 0.4)))
                        .reviewStatus(AuditReviewStatus.OPEN)
                        .build());
        flushAndClear();

        handler.run(new RecordingJobContext(parameters(false), 12).withStartedBy(adminId));
        flushAndClear();

        assertThat(reload(atTheThreshold).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reload(belowARaisedThreshold).getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(reload(lowUnderTheDefault).getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
    }

    @Test
    void dryRun_countsEverythingAndWritesNothing() {
        RecordingJobContext context = new RecordingJobContext(parameters(true), 10).withStartedBy(adminId);

        handler.run(context);
        flushAndClear();

        assertThat(context.summary()).containsExactlyInAnyOrderEntriesOf(expectedSummary());
        assertThat(usage(kurtaWithTwoChanges)).isEqualTo("Casual");
        assertThat(usage(sareeFromTheDataset)).isEqualTo("Casual");
        assertThat(usage(dupattaWithoutUsage)).isNull();
        assertThat(reload(appliedTwoChanges).getReviewStatus()).isEqualTo(AuditReviewStatus.APPLIED);
        assertThat(codec.decodeChanges(reload(appliedTwoChanges).getAppliedChanges())).hasSize(2);
        assertThat(reload(appliedUsageOnly).getReviewStatus()).isEqualTo(AuditReviewStatus.APPLIED);
        assertThat(codec.decodeSuggestions(reload(openFixWithColour).getSuggestions())).hasSize(2);
        assertThat(reload(openFixUsageOnly).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reload(openReviewUsageOnly).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reload(reviewLowUsageWithoutSuggestions).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reload(reviewSuggestingThePin).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(codec.decodeSuggestions(reload(reviewLowUsageAndColour).getSuggestions())).hasSize(1);
        verify(productChangeNotifier, never()).notifyAfterCommit(any(), any());
        assertThat(handler.total(parameters(false))).isEqualTo(10);
    }

    @Test
    void run_restoresThePinsAndTrimsOrDismissesTheRows() {
        RecordingJobContext context = new RecordingJobContext(parameters(false), 10).withStartedBy(adminId);

        handler.run(context);
        flushAndClear();

        assertThat(context.summary()).containsExactlyInAnyOrderEntriesOf(expectedSummary());
        assertThat(context.processed()).isEqualTo(10);
        assertThat(context.failed()).isZero();

        assertThat(usage(kurtaWithTwoChanges)).isEqualTo("Ethnic");
        assertThat(productRepository.findById(kurtaWithTwoChanges.getId()).orElseThrow().getBaseColour())
                .isEqualTo("Black");
        CatalogAudit trimmed = reload(appliedTwoChanges);
        assertThat(trimmed.getReviewStatus()).isEqualTo(AuditReviewStatus.APPLIED);
        assertThat(codec.decodeChanges(trimmed.getAppliedChanges())).containsExactly(
                new FieldChange(CatalogField.BASE_COLOUR, "Blue", "Black", FieldChangeSource.SUGGESTED));

        assertThat(usage(kurtiWithOnlyTheUsageChange)).isEqualTo("Ethnic");
        CatalogAudit dismissed = reload(appliedUsageOnly);
        assertThat(dismissed.getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(dismissed.getAppliedChanges()).isNull();
        assertThat(dismissed.getReviewedBy()).isEqualTo(adminId);
        assertThat(dismissed.getReviewedAt()).isNotNull();

        assertThat(usage(sareeFromTheDataset)).isEqualTo("Ethnic");
        assertThat(usage(dupattaWithoutUsage)).isEqualTo("Ethnic");
        assertThat(usage(retiredKurta)).isEqualTo("Casual");
        assertThat(usage(casualShirt)).isEqualTo("Casual");
        assertThat(codec.decodeChanges(reload(appliedOnShirt).getAppliedChanges())).hasSize(1);

        CatalogAudit openTrimmed = reload(openFixWithColour);
        assertThat(openTrimmed.getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(codec.decodeSuggestions(openTrimmed.getSuggestions()))
                .extracting(AuditSuggestion::attribute).containsExactly(AuditAttribute.BASE_COLOUR);
        CatalogAudit openDismissed = reload(openFixUsageOnly);
        assertThat(openDismissed.getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(openDismissed.getReviewedBy()).isEqualTo(adminId);
        assertThat(codec.decodeSuggestions(openDismissed.getSuggestions())).isEmpty();
        CatalogAudit reviewWithAUsageSuggestion = reload(openReviewUsageOnly);
        assertThat(reviewWithAUsageSuggestion.getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(reviewWithAUsageSuggestion.getReviewedBy()).isEqualTo(adminId);
        assertThat(codec.decodeSuggestions(reviewWithAUsageSuggestion.getSuggestions())).isEmpty();
        assertThat(codec.decodeSuggestions(reload(openOnShirt).getSuggestions())).hasSize(1);

        CatalogAudit reviewWithoutSuggestions = reload(reviewLowUsageWithoutSuggestions);
        assertThat(reviewWithoutSuggestions.getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(reviewWithoutSuggestions.getReviewedBy()).isEqualTo(adminId);
        assertThat(reviewWithoutSuggestions.getReviewedAt()).isNotNull();
        assertThat(reload(reviewSuggestingThePin).getReviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        CatalogAudit reviewKeptForTheColour = reload(reviewLowUsageAndColour);
        assertThat(reviewKeptForTheColour.getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reviewKeptForTheColour.getReviewedBy()).isNull();
        assertThat(codec.decodeSuggestions(reviewKeptForTheColour.getSuggestions())).isEmpty();
        CatalogAudit reviewLeftAlone = reload(reviewLowUsageAndColourWithoutSuggestions);
        assertThat(reviewLeftAlone.getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(reviewLeftAlone.getReviewedBy()).isNull();
        assertThat(reload(reviewOnAnUnpinnedType).getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);

        verify(productChangeNotifier).notifyAfterCommit(eq(Set.of(kurtaWithTwoChanges.getId())), any());
        verify(productChangeNotifier).notifyAfterCommit(eq(Set.of(sareeFromTheDataset.getId())), any());
    }

    @Test
    void aSecondRun_findsNothingToDo() {
        handler.run(new RecordingJobContext(parameters(false), 10).withStartedBy(adminId));
        flushAndClear();

        RecordingJobContext second = new RecordingJobContext(parameters(false), 0).withStartedBy(adminId);
        handler.run(second);

        assertThat(handler.total(parameters(false))).isZero();
        assertThat(second.summary()).isEmpty();
        assertThat(second.processed()).isZero();
    }

    @Test
    void run_resumesFromTheOpenRowsPhaseCheckpoint() {
        RecordingJobContext context = new RecordingJobContext(parameters(false), 10).withStartedBy(adminId)
                .withCheckpoint("OPEN_ROWS:" + new UUID(0, 0));

        handler.run(context);
        flushAndClear();

        assertThat(usage(sareeFromTheDataset)).isEqualTo("Casual");
        assertThat(context.summary()).containsOnlyKeys(AuditPinRepairJobHandler.OPEN_ROWS_TRIMMED,
                AuditPinRepairJobHandler.OPEN_ROWS_DISMISSED);
    }

    @Test
    void idsFromBothHalvesOfTheUuidRange_areEachFoundAndCountedOnce() {
        UUID lowProduct = UUID.fromString("00000000-0000-0000-0000-000000000001");
        UUID highProduct = UUID.fromString("ffffffff-ffff-ffff-ffff-fffffffffff1");
        insertCasualKurta(lowProduct);
        insertCasualKurta(highProduct);
        insertOpenUsageRow(UUID.fromString("00000000-0000-0000-0000-0000000000a1"), lowProduct);
        insertOpenUsageRow(UUID.fromString("ffffffff-ffff-ffff-ffff-fffffffffff2"), highProduct);
        insertOpenUsageRow(UUID.fromString("80000000-0000-0000-0000-000000000000"), highProduct);
        flushAndClear();
        RecordingJobContext context = new RecordingJobContext(parameters(true), 15).withStartedBy(adminId);

        handler.run(context);

        assertThat(handler.total(parameters(true))).isEqualTo(15);
        assertThat(context.processed()).isEqualTo(15);
        assertThat(context.summary())
                .containsEntry(AuditPinRepairJobHandler.PRODUCTS_RESTORED, 6L)
                .containsEntry(AuditPinRepairJobHandler.OPEN_ROWS_TRIMMED, 2L)
                .containsEntry(AuditPinRepairJobHandler.OPEN_ROWS_DISMISSED, 7L);
    }

    private Map<String, Long> expectedSummary() {
        return Map.of(
                AuditPinRepairJobHandler.PRODUCTS_RESTORED, 4L,
                AuditPinRepairJobHandler.APPLIED_ROWS_TRIMMED, 1L,
                AuditPinRepairJobHandler.APPLIED_ROWS_DISMISSED, 1L,
                AuditPinRepairJobHandler.OPEN_ROWS_TRIMMED, 2L,
                AuditPinRepairJobHandler.OPEN_ROWS_DISMISSED, 4L);
    }

    private void insertCasualKurta(UUID id) {
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, article_type, usage, garment_role, description, created_at)
                        VALUES (:id, :externalId, 'Kurtas', 'Casual', 'TOP', 'A kurta', now())
                        """)
                .setParameter("id", id)
                .setParameter("externalId", id.toString())
                .executeUpdate();
    }

    private void insertOpenUsageRow(UUID id, UUID productId) {
        entityManager.createNativeQuery("""
                        INSERT INTO catalog_audits (id, product_id, classifier_model, thresholds, scores, suggestions,
                            score, verdict, review_status, created_at)
                        VALUES (:id, :productId, 'nace-ai/drex-max-v2', CAST('{}' AS jsonb), CAST('{}' AS jsonb),
                            CAST(:suggestions AS jsonb), 0.1, 'FIX', 'OPEN', now())
                        """)
                .setParameter("id", id)
                .setParameter("productId", productId)
                .setParameter("suggestions", codec.encodeSuggestions(
                        List.of(suggestion(AuditAttribute.USAGE, "Casual", "Formal"))))
                .executeUpdate();
    }

    private Product product(String articleType, @Nullable String usage, String colour,
                            @Nullable LocalDateTime retiredAt) {
        return productRepository.saveAndFlush(Product.builder().externalId(UUID.randomUUID().toString())
                .articleType(articleType).usage(usage).baseColour(colour)
                .garmentRole(new GarmentRoleResolver().resolve(articleType).orElse(GarmentRole.TOP))
                .description("A " + articleType).retiredAt(retiredAt).build());
    }

    private CatalogAudit applied(Product product, List<FieldChange> changes) {
        return catalogAuditRepository.saveAndFlush(base(product, AuditVerdict.FIX, List.of())
                .reviewStatus(AuditReviewStatus.APPLIED)
                .appliedChanges(codec.encodeChanges(changes))
                .reviewedBy(adminId)
                .reviewedAt(LocalDateTime.of(2026, 12, 8, 9, 0))
                .build());
    }

    private CatalogAudit open(Product product, AuditVerdict verdict, List<AuditSuggestion> suggestions) {
        return catalogAuditRepository.saveAndFlush(base(product, verdict, suggestions)
                .reviewStatus(AuditReviewStatus.OPEN)
                .build());
    }

    private CatalogAudit openReview(Product product, Map<AuditCheck, Double> scores,
                                    List<AuditSuggestion> suggestions) {
        return catalogAuditRepository.saveAndFlush(base(product, AuditVerdict.REVIEW, suggestions)
                .scores(codec.encodeChecks(scores))
                .reviewStatus(AuditReviewStatus.OPEN)
                .build());
    }

    private CatalogAudit.CatalogAuditBuilder<?, ?> base(Product product, AuditVerdict verdict,
                                                         List<AuditSuggestion> suggestions) {
        return CatalogAudit.builder()
                .product(product)
                .classifierModel("nace-ai/drex-max-v2")
                .thresholds(codec.encodeChecks(Map.of(AuditCheck.USAGE, 0.5)))
                .scores(codec.encodeChecks(Map.of(AuditCheck.USAGE, 0.1)))
                .suggestions(codec.encodeSuggestions(suggestions))
                .score(new BigDecimal("0.1000"))
                .verdict(verdict);
    }

    private static AuditSuggestion suggestion(AuditAttribute attribute, String current, String suggested) {
        return new AuditSuggestion(attribute, current, suggested, 0.95, 0.05, List.of());
    }

    private @Nullable String usage(Product product) {
        return productRepository.findById(product.getId()).orElseThrow().getUsage();
    }

    private CatalogAudit reload(CatalogAudit audit) {
        return catalogAuditRepository.findById(audit.getId()).orElseThrow();
    }

    private static JobParameters parameters(boolean dryRun) {
        return new JobParameters(null, null, null, null, null, null, dryRun, null);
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
