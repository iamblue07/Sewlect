package com.sewlect.catalog.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.dto.BulkApplyPreviewResponse;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.CatalogAuditResponseAssembler;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Limit;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CatalogAuditReviewServiceTest {

    @Mock
    private CatalogAuditRepository catalogAuditRepository;

    @Mock
    private CatalogVocabularyQueryService vocabularyQueryService;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductRetirementService productRetirementService;

    @Mock
    private ProductChangeNotifier productChangeNotifier;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private final CatalogAuditJsonCodec codec = new CatalogAuditJsonCodec(JsonMapper.builder().build());
    private final UUID adminId = UUID.randomUUID();
    private CatalogAuditReviewService service;
    private Product product;

    @BeforeEach
    void setUp() {
        ProductAttributeEditor editor = new ProductAttributeEditor(productRepository, new GarmentRoleResolver());
        service = new CatalogAuditReviewService(catalogAuditRepository, vocabularyQueryService, editor,
                productRetirementService, productChangeNotifier, codec, new CatalogAuditResponseAssembler(codec),
                securityEventLogger, Clock.systemUTC());
        product = Product.builder().id(UUID.randomUUID()).productDisplayName("Navy Tee").gender("Men")
                .articleType("Shirts").masterCategory("Apparel").subCategory("Topwear").garmentRole(GarmentRole.TOP)
                .baseColour("Navy Blue").usage("Casual").build();
    }

    @Test
    void apply_articleTypeChangeAlsoMovesCategoriesAndRoleAndStoresTheBeforeValues() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX, List.of());
        stubLock(audit);
        when(vocabularyQueryService.contains(AuditAttribute.ARTICLE_TYPE, "Jeans")).thenReturn(true);
        when(productRepository.findCategoryPairings(eq("Jeans"), any(Limit.class)))
                .thenReturn(List.of(pairing("Apparel", "Bottomwear")));

        CatalogAuditResponse response = service.apply(audit.getId(), Map.of(AuditAttribute.ARTICLE_TYPE, "Jeans"), adminId);

        assertThat(product.getArticleType()).isEqualTo("Jeans");
        assertThat(product.getSubCategory()).isEqualTo("Bottomwear");
        assertThat(product.getGarmentRole()).isEqualTo(GarmentRole.BOTTOM);
        assertThat(response.reviewStatus()).isEqualTo(AuditReviewStatus.APPLIED);
        assertThat(codec.decodeChanges(audit.getAppliedChanges())).containsExactly(
                new FieldChange(CatalogField.ARTICLE_TYPE, "Shirts", "Jeans"),
                new FieldChange(CatalogField.SUB_CATEGORY, "Topwear", "Bottomwear"),
                new FieldChange(CatalogField.GARMENT_ROLE, "TOP", "BOTTOM"));
        verify(productChangeNotifier).notifyAfterCommit(Set.of(product.getId()), ProductChangeKind.ROLE_CHANGED);
        verify(securityEventLogger).catalogAuditApplied(adminId, audit.getId(), product.getId());
    }

    @Test
    void apply_colourChangeKeepsTheRoleAndDoesNotDropFeedEntries() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX, List.of());
        stubLock(audit);
        when(vocabularyQueryService.contains(AuditAttribute.BASE_COLOUR, "Black")).thenReturn(true);

        service.apply(audit.getId(), Map.of(AuditAttribute.BASE_COLOUR, "Black"), adminId);

        assertThat(product.getBaseColour()).isEqualTo("Black");
        verify(productChangeNotifier).notifyAfterCommit(Set.of(product.getId()), ProductChangeKind.ATTRIBUTES_CHANGED);
    }

    @Test
    void apply_valueOutsideTheVocabulary_isAFieldErrorAndChangesNothing() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX, List.of());
        stubLock(audit);
        when(vocabularyQueryService.contains(AuditAttribute.USAGE, "Party")).thenReturn(false);

        assertThatThrownBy(() -> service.apply(audit.getId(), Map.of(AuditAttribute.USAGE, "Party"), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class,
                        e -> assertThat(e.getFieldErrors()).containsOnlyKeys("changes.USAGE"));
        assertThat(product.getUsage()).isEqualTo("Casual");
        assertThat(audit.getReviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
    }

    @Test
    void apply_auditNotOpen_is409() {
        CatalogAudit audit = audit(AuditReviewStatus.DISMISSED, AuditVerdict.FIX, List.of());
        stubLock(audit);

        assertThatThrownBy(() -> service.apply(audit.getId(), Map.of(AuditAttribute.USAGE, "Formal"), adminId))
                .isInstanceOf(ConflictException.class);
    }

    @Test
    void revert_restoresTheBeforeValuesAndReopens() {
        CatalogAudit audit = audit(AuditReviewStatus.APPLIED, AuditVerdict.FIX, List.of());
        product.setArticleType("Jeans");
        product.setGarmentRole(GarmentRole.BOTTOM);
        audit.setAppliedChanges(codec.encodeChanges(List.of(
                new FieldChange(CatalogField.ARTICLE_TYPE, "Shirts", "Jeans"),
                new FieldChange(CatalogField.GARMENT_ROLE, "TOP", "BOTTOM"))));
        stubLock(audit);

        CatalogAuditResponse response = service.revert(audit.getId(), adminId);

        assertThat(product.getArticleType()).isEqualTo("Shirts");
        assertThat(product.getGarmentRole()).isEqualTo(GarmentRole.TOP);
        assertThat(response.reviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        assertThat(response.appliedChanges()).isEmpty();
        verify(productChangeNotifier).notifyAfterCommit(Set.of(product.getId()), ProductChangeKind.ROLE_CHANGED);
        verify(securityEventLogger).catalogAuditReverted(adminId, audit.getId(), product.getId());
    }

    @Test
    void revert_auditNotApplied_is409() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX, List.of());
        stubLock(audit);

        assertThatThrownBy(() -> service.revert(audit.getId(), adminId)).isInstanceOf(ConflictException.class);
    }

    @Test
    void retireThenReopen_retiresAndRestoresTheProduct() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.RETIRE, List.of());
        stubLock(audit);

        assertThat(service.retire(audit.getId(), adminId).reviewStatus()).isEqualTo(AuditReviewStatus.RETIRED);
        verify(productRetirementService).retire(product.getId(), adminId);

        assertThat(service.reopen(audit.getId(), adminId).reviewStatus()).isEqualTo(AuditReviewStatus.OPEN);
        verify(productRetirementService).restore(product.getId(), adminId);
        verify(securityEventLogger).catalogAuditReopened(adminId, audit.getId());
    }

    @Test
    void dismissThenReopen_leavesTheProductAlone() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.REVIEW, List.of());
        stubLock(audit);

        assertThat(service.dismiss(audit.getId(), adminId).reviewStatus()).isEqualTo(AuditReviewStatus.DISMISSED);
        assertThat(audit.getReviewedBy()).isEqualTo(adminId);
        assertThat(service.reopen(audit.getId(), adminId).reviewStatus()).isEqualTo(AuditReviewStatus.OPEN);

        verify(productRetirementService, never()).restore(any(), any());
        verify(securityEventLogger).catalogAuditDismissed(adminId, audit.getId());
    }

    @Test
    void reopen_openAudit_is409() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.REVIEW, List.of());
        stubLock(audit);

        assertThatThrownBy(() -> service.reopen(audit.getId(), adminId)).isInstanceOf(ConflictException.class);
    }

    @Test
    void qualifyingChanges_needEveryDifferingSuggestionAtOrAboveTheConfidence() {
        List<AuditSuggestion> suggestions = List.of(
                suggestion(AuditAttribute.ARTICLE_TYPE, "Shirts", "Tshirts", 0.95),
                suggestion(AuditAttribute.BASE_COLOUR, "Navy Blue", "Blue", 0.85),
                suggestion(AuditAttribute.USAGE, "Casual", "Casual", 0.2));

        assertThat(CatalogAuditReviewService.qualifyingChanges(suggestions, 0.8))
                .containsOnly(Map.entry(AuditAttribute.ARTICLE_TYPE, "Tshirts"), Map.entry(AuditAttribute.BASE_COLOUR, "Blue"));
        assertThat(CatalogAuditReviewService.qualifyingChanges(suggestions, 0.9)).isEmpty();
        assertThat(CatalogAuditReviewService.qualifyingChanges(List.of(suggestions.get(2)), 0.0)).isEmpty();
    }

    @Test
    void bulkPreview_countsQualifyingAuditsAndTheirChanges() {
        when(catalogAuditRepository.findSuggestions(AuditReviewStatus.OPEN, AuditVerdict.FIX)).thenReturn(List.of(
                row(List.of(suggestion(AuditAttribute.ARTICLE_TYPE, "Shirts", "Tshirts", 0.95),
                        suggestion(AuditAttribute.USAGE, "Casual", "Sports", 0.91))),
                row(List.of(suggestion(AuditAttribute.GENDER, "Men", "Women", 0.6)))));

        BulkApplyPreviewResponse preview = service.bulkPreview(0.9);

        assertThat(preview.audits()).isEqualTo(1);
        assertThat(preview.changes()).isEqualTo(2);
    }

    @Test
    void bulkPreview_confidenceOutOfRange_isAFieldError() {
        assertThatThrownBy(() -> service.bulkPreview(1.2)).isInstanceOf(FieldValidationException.class);
    }

    @Test
    void applySuggested_appliesOnlyAnOpenFixWhoseSuggestionsAllQualify() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX,
                List.of(suggestion(AuditAttribute.BASE_COLOUR, "Navy Blue", "Blue", 0.95)));
        stubLock(audit);

        assertThat(service.applySuggested(audit.getId(), 0.9, adminId)).isTrue();

        assertThat(product.getBaseColour()).isEqualTo("Blue");
        assertThat(audit.getReviewStatus()).isEqualTo(AuditReviewStatus.APPLIED);
        verify(vocabularyQueryService, never()).contains(any(), any());
    }

    @Test
    void applySuggested_belowTheConfidence_isSkipped() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.FIX,
                List.of(suggestion(AuditAttribute.BASE_COLOUR, "Navy Blue", "Blue", 0.7)));
        stubLock(audit);

        assertThat(service.applySuggested(audit.getId(), 0.9, adminId)).isFalse();

        assertThat(product.getBaseColour()).isEqualTo("Navy Blue");
        verify(productChangeNotifier, never()).notifyAfterCommit(any(), any());
    }

    private void stubLock(CatalogAudit audit) {
        when(catalogAuditRepository.findForUpdate(audit.getId())).thenReturn(Optional.of(audit));
    }

    @Test
    void responses_carryDatesAsUtcInstants() {
        CatalogAudit audit = audit(AuditReviewStatus.OPEN, AuditVerdict.REVIEW, List.of());
        stubLock(audit);

        CatalogAuditResponse response = service.dismiss(audit.getId(), adminId);

        assertThat(response.createdAt()).isEqualTo(Instant.parse("2026-12-06T10:00:00Z"));
        assertThat(response.reviewedAt())
                .isEqualTo(audit.getReviewedAt().toInstant(ZoneOffset.UTC));
    }

    private CatalogAudit audit(AuditReviewStatus status, AuditVerdict verdict, List<AuditSuggestion> suggestions) {
        return CatalogAudit.builder()
                .id(UUID.randomUUID())
                .product(product)
                .classifierModel("typesafe/jev-1.14.0")
                .thresholds(codec.encodeChecks(Map.of(AuditCheck.SINGLE_ITEM, 0.5)))
                .scores(codec.encodeChecks(Map.of(AuditCheck.SINGLE_ITEM, 0.9)))
                .suggestions(codec.encodeSuggestions(suggestions))
                .score(new BigDecimal("0.2000"))
                .verdict(verdict)
                .reviewStatus(status)
                .createdAt(LocalDateTime.of(2026, 12, 6, 10, 0))
                .build();
    }

    private AuditSuggestion suggestion(AuditAttribute attribute, String current, String suggested, double confidence) {
        return new AuditSuggestion(attribute, current, suggested, confidence, 0.1, List.of());
    }

    private CatalogAuditRepository.AuditSuggestions row(List<AuditSuggestion> suggestions) {
        UUID id = UUID.randomUUID();
        String json = codec.encodeSuggestions(suggestions);
        return new CatalogAuditRepository.AuditSuggestions() {
            @Override
            public UUID getId() {
                return id;
            }

            @Override
            public String getSuggestions() {
                return json;
            }
        };
    }

    private ProductRepository.CategoryPairing pairing(String master, String sub) {
        return new ProductRepository.CategoryPairing() {
            @Override
            public String getMasterCategory() {
                return master;
            }

            @Override
            public String getSubCategory() {
                return sub;
            }

            @Override
            public long getFrequency() {
                return 10;
            }
        };
    }
}
