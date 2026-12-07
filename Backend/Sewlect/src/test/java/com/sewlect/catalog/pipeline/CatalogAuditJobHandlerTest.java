package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.properties.CatalogAuditProperties;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.CatalogAuditPersistenceService;
import com.sewlect.catalog.service.CatalogAuditService;
import com.sewlect.catalog.service.CatalogVocabularyQueryService;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.service.JevClassifierClient;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CatalogAuditJobHandlerTest {

    @Mock
    private ProductRepository productRepository;

    @Mock
    private CatalogAuditService catalogAuditService;

    @Mock
    private CatalogAuditPersistenceService persistenceService;

    @Mock
    private CatalogVocabularyQueryService vocabularyQueryService;

    @Mock
    private AiModelSelection aiModelSelection;

    @Mock
    private JevClassifierClient jevClassifierClient;

    private CatalogAuditJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new CatalogAuditJobHandler(productRepository, catalogAuditService, persistenceService,
                vocabularyQueryService, aiModelSelection, jevClassifierClient, new CatalogAuditProperties(2, 10));
    }

    @Test
    void run_storesEachOutcomeCountsVerdictsAndTokensAndLeavesAFailedProductUnaudited() {
        Product good = product();
        Product bad = product();
        when(aiModelSelection.classifierModel()).thenReturn("typesafe/jev-1.14.0");
        when(vocabularyQueryService.allFrequencies()).thenReturn(Map.of());
        when(productRepository.findAuditableAfter(any(), anyInt(), anyBoolean(), any())).thenReturn(List.of(good, bad), List.of());
        when(catalogAuditService.audit(argThat(p -> p != null && p.id().equals(good.getId())), any()))
                .thenReturn(new AuditOutcome(Map.of(AuditCheck.SINGLE_ITEM, 0.9), List.of(), AuditVerdict.OK,
                        new BigDecimal("0.9000"), 700, 3));
        when(catalogAuditService.audit(argThat(p -> p != null && p.id().equals(bad.getId())), any()))
                .thenThrow(new IllegalStateException("Jev timed out"));
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, null, Map.of("NAME", 0.2), null, null), 2);

        handler.run(context);

        verify(persistenceService).record(eq(context.jobId()), eq(good.getId()), any(), any());
        verify(persistenceService, never()).record(any(), eq(bad.getId()), any(), any());
        assertThat(context.processed()).isEqualTo(1);
        assertThat(context.failed()).isEqualTo(1);
        assertThat(context.errorSubjects()).containsExactly(bad.getId().toString());
        assertThat(context.summary()).containsEntry("OK", 1L)
                .containsEntry(CatalogAuditJobHandler.INPUT_TOKENS, 700L)
                .containsEntry(CatalogAuditJobHandler.OUTPUT_TOKENS, 3L);
    }

    @Test
    void run_passesTheRequestedThresholdsAndTheSelectedModel() {
        Product product = product();
        when(aiModelSelection.classifierModel()).thenReturn("typesafe/jev");
        when(vocabularyQueryService.allFrequencies()).thenReturn(Map.of());
        when(productRepository.findAuditableAfter(any(), anyInt(), anyBoolean(), any())).thenReturn(List.of(product));
        when(catalogAuditService.audit(any(), any())).thenReturn(new AuditOutcome(Map.of(), List.of(),
                AuditVerdict.OK, BigDecimal.ONE, 0, 0));
        RecordingJobContext context = new RecordingJobContext(
                new JobParameters(1, null, Map.of("NAME", 0.2, "USAGE", 0.7), null, null), 1);

        handler.run(context);

        ArgumentCaptor<AuditRunSettings> settings = ArgumentCaptor.forClass(AuditRunSettings.class);
        verify(catalogAuditService).audit(any(AuditedProduct.class), settings.capture());
        assertThat(settings.getValue().model()).isEqualTo("typesafe/jev");
        assertThat(settings.getValue().threshold(AuditCheck.NAME)).isEqualTo(0.2);
        assertThat(settings.getValue().threshold(AuditCheck.USAGE)).isEqualTo(0.7);
        assertThat(settings.getValue().threshold(AuditCheck.GENDER)).isEqualTo(AuditCheck.DEFAULT_THRESHOLD);
    }

    @Test
    void run_cancelBetweenChunks_stopsBeforeTheNextChunk() {
        when(aiModelSelection.classifierModel()).thenReturn("typesafe/jev");
        when(vocabularyQueryService.allFrequencies()).thenReturn(Map.of());
        when(productRepository.findAuditableAfter(any(), anyInt(), anyBoolean(), any())).thenReturn(List.of(product()));
        when(catalogAuditService.audit(any(), any())).thenReturn(new AuditOutcome(Map.of(), List.of(),
                AuditVerdict.OK, BigDecimal.ONE, 0, 0));
        RecordingJobContext context = new RecordingJobContext(JobParameters.NONE, 50).cancelAfterReports(1);

        handler.run(context);

        assertThat(context.progressReports()).isEqualTo(1);
    }

    @Test
    void validate_unknownOrLowercaseCheckOrOutOfRangeThreshold_isAFieldError() {
        Map<String, Double> thresholds = new LinkedHashMap<>();
        thresholds.put("colour", 0.5);
        thresholds.put("gender", 0.5);
        thresholds.put("USAGE", 1.5);
        thresholds.put("BASE_COLOUR", 0.4);
        Map<String, String> errors = new LinkedHashMap<>();

        handler.validate(new JobParameters(null, null, thresholds, null, null), errors);

        assertThat(errors).containsOnlyKeys("thresholds.colour", "thresholds.gender", "thresholds.USAGE");
    }

    @Test
    void validate_classifierNotConfigured_is503() {
        doThrow(new ServiceUnavailableException("not configured")).when(jevClassifierClient).requireConfigured();

        assertThatThrownBy(() -> handler.validate(JobParameters.NONE, new LinkedHashMap<>()))
                .isInstanceOf(ServiceUnavailableException.class);
    }

    @Test
    void total_isTheUnauditedCountCappedByTheLimit() {
        when(productRepository.countAuditable(false, new UUID(0, 0))).thenReturn(44_000L);

        assertThat(handler.total(new JobParameters(500, null, null, null, null))).isEqualTo(500);
        assertThat(handler.total(JobParameters.NONE)).isEqualTo(44_000);
    }

    @Test
    void reaudit_isAcceptedOnlyByTheAuditJob() {
        assertThat(handler.acceptedParameters()).contains(JobParameter.REAUDIT);
    }

    @Test
    void run_reaudit_scopesTheSelectionByTheCurrentJob() {
        Product product = product();
        when(aiModelSelection.classifierModel()).thenReturn("typesafe/jev");
        when(vocabularyQueryService.allFrequencies()).thenReturn(Map.of());
        RecordingJobContext context = new RecordingJobContext(new JobParameters(null, null, null, null, true), 1);
        when(productRepository.findAuditableAfter(new UUID(0, 0), 1, true, context.jobId()))
                .thenReturn(List.of(product));
        when(catalogAuditService.audit(any(), any())).thenReturn(new AuditOutcome(Map.of(), List.of(),
                AuditVerdict.OK, BigDecimal.ONE, 0, 0));

        handler.run(context);

        verify(persistenceService).record(eq(context.jobId()), eq(product.getId()), any(), any());
    }

    @Test
    void total_withReaudit_countsTheWiderScope() {
        when(productRepository.countAuditable(true, new UUID(0, 0))).thenReturn(700L);

        assertThat(handler.total(new JobParameters(null, null, null, null, true))).isEqualTo(700);
    }

    private Product product() {
        return Product.builder().id(UUID.randomUUID()).description("A shirt").productDisplayName("Shirt")
                .gender("Men").articleType("Shirts").baseColour("White").usage("Casual").build();
    }
}
