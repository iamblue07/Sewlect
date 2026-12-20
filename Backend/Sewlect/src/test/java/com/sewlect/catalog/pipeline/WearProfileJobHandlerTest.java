package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.WearProfileOutcome;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearProfileMode;
import com.sewlect.catalog.properties.CatalogWearProfileProperties;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.service.WearProfilePersistenceService;
import com.sewlect.catalog.service.WearProfileService;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.service.DecisionModelClient;
import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.enums.JobUnavailableReason;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.support.ChunkedJobRunners;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tools.jackson.databind.json.JsonMapper;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class WearProfileJobHandlerTest {

    private static final String MODEL = "nace-ai/drex-max-v2";
    private static final LocalDateTime NOW = LocalDateTime.of(2026, 12, 17, 10, 0);
    private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-12-17T10:00:00Z"), ZoneOffset.UTC);
    private static final UUID FIRST = new UUID(0, 0);
    private static final WearProfileMetaCodec META_CODEC = new WearProfileMetaCodec(JsonMapper.builder().build());

    @Mock
    private ProductRepository productRepository;

    @Mock
    private WearProfileService wearProfileService;

    @Mock
    private WearProfilePersistenceService persistenceService;

    @Mock
    private AiModelSelection aiModelSelection;

    @Mock
    private DecisionModelClient decisionModelClient;

    private WearProfileJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new WearProfileJobHandler(productRepository, wearProfileService, persistenceService,
                META_CODEC, aiModelSelection, decisionModelClient, new CatalogWearProfileProperties(2, 10), CLOCK, ChunkedJobRunners.create());
        lenient().when(aiModelSelection.classifierModel()).thenReturn(MODEL);
    }

    @Test
    void describesItself() {
        assertThat(handler.type()).isEqualTo("WEAR_PROFILE");
        assertThat(handler.conflictGroup()).isEqualTo("WEAR_PROFILE");
        assertThat(handler.labelKey()).isEqualTo("admin.job.wearProfile");
        assertThat(handler.acceptedParameters()).containsExactlyInAnyOrder(JobParameter.LIMIT, JobParameter.MODE);
    }

    @Test
    void availability_needsTheJudgeKey() {
        when(decisionModelClient.configured()).thenReturn(false);
        assertThat(handler.availability())
                .isEqualTo(JobAvailability.unavailable(JobUnavailableReason.PROVIDER_NOT_CONFIGURED));

        when(decisionModelClient.configured()).thenReturn(true);
        assertThat(handler.availability()).isEqualTo(JobAvailability.AVAILABLE);
    }

    @Test
    void total_isThePendingCountCappedByTheLimit() {
        when(productRepository.countWearProfilable(WearProfileMode.NEW, NOW)).thenReturn(40_000L);
        when(productRepository.countWearProfilable(WearProfileMode.ALL, NOW)).thenReturn(41_000L);

        assertThat(handler.total(parameters(200, null))).isEqualTo(200);
        assertThat(handler.total(parameters(null, null))).isEqualTo(40_000);
        assertThat(handler.total(parameters(null, "ALL"))).isEqualTo(41_000);
    }

    @Test
    void run_savesEveryProductAndCountsJudgeCallsTokensAndSources() {
        Product ruleOnly = product();
        Product judged = product();
        when(productRepository.findWearProfilableAfter(FIRST, 2, WearProfileMode.NEW, NOW)).thenReturn(List.of(ruleOnly, judged));
        when(wearProfileService.profile(argThat(s -> s != null && s.id().equals(ruleOnly.getId())), eq(MODEL)))
                .thenReturn(new WearProfileOutcome(Map.of(
                        WearAttribute.WARMTH, WearValue.rule(Warmth.LIGHT),
                        WearAttribute.FORMALITY_LEVEL, WearValue.keyword(FormalityLevel.CASUAL)), false, 0, 0));
        when(wearProfileService.profile(argThat(s -> s != null && s.id().equals(judged.getId())), eq(MODEL)))
                .thenReturn(new WearProfileOutcome(Map.of(
                        WearAttribute.WARMTH, WearValue.judge(Warmth.MEDIUM, 0.8),
                        WearAttribute.TRADITION, WearValue.rule(Tradition.WESTERN)), true, 650, 4));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 2);

        handler.run(context);

        assertThat(context.processed()).isEqualTo(2);
        assertThat(context.summary()).containsOnly(
                Map.entry(WearProfileJobHandler.PROFILED, 2L),
                Map.entry(WearProfileJobHandler.JUDGE_CALLS, 1L),
                Map.entry(WearProfileJobHandler.INPUT_TOKENS, 650L),
                Map.entry(WearProfileJobHandler.OUTPUT_TOKENS, 4L),
                Map.entry("bySource.warmth.rule", 1L),
                Map.entry("bySource.warmth.judge", 1L),
                Map.entry("bySource.formalityLevel.keyword", 1L),
                Map.entry("bySource.tradition.rule", 1L));
        assertThat(context.checkpoint()).contains(NOW + "|" + judged.getId());
        assertThat(context.longSteps()).isEqualTo(1);
    }

    @Test
    void run_aProductChangedMeanwhile_isSkippedNotProfiled() {
        Product changed = product();
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.NEW, NOW)).thenReturn(List.of(changed));
        when(wearProfileService.profile(any(), eq(MODEL))).thenReturn(new WearProfileOutcome(Map.of(
                WearAttribute.WARMTH, WearValue.judge(Warmth.HEAVY, 0.9)), true, 600, 2));
        when(persistenceService.save(any(), any())).thenReturn(false);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 1);

        handler.run(context);

        assertThat(context.summary()).containsEntry(WearProfileJobHandler.SKIPPED, 1L)
                .containsEntry(WearProfileJobHandler.JUDGE_CALLS, 1L)
                .doesNotContainKey(WearProfileJobHandler.PROFILED)
                .doesNotContainKey("bySource.warmth.judge");
        assertThat(context.processed()).isEqualTo(1);
    }

    @Test
    void run_aFailedProduct_isRecordedAndTheRestContinue() {
        Product broken = product();
        Product fine = product();
        when(productRepository.findWearProfilableAfter(FIRST, 2, WearProfileMode.NEW, NOW)).thenReturn(List.of(broken, fine));
        when(wearProfileService.profile(argThat(s -> s != null && s.id().equals(broken.getId())), eq(MODEL)))
                .thenThrow(new IllegalStateException("no answer"));
        when(wearProfileService.profile(argThat(s -> s != null && s.id().equals(fine.getId())), eq(MODEL)))
                .thenReturn(new WearProfileOutcome(Map.of(), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 2);

        handler.run(context);

        assertThat(context.errorSubjects()).containsExactly(broken.getId().toString());
        assertThat(context.processed()).isEqualTo(1);
        assertThat(context.failed()).isEqualTo(1);
    }

    @Test
    void run_aProviderRefusal_stopsTheJobAndKeepsTheCheckpointBeforeTheChunk() {
        Product first = product();
        Product refused = product();
        Product third = product();
        when(productRepository.findWearProfilableAfter(FIRST, 3, WearProfileMode.NEW, NOW)).thenReturn(List.of(first, refused, third));
        when(wearProfileService.profile(argThat(s -> s != null && s.id().equals(refused.getId())), eq(MODEL)))
                .thenThrow(new ProviderAccountException("DeepInfra", 402, "Insufficient balance"));
        lenient().when(wearProfileService.profile(argThat(s -> s != null && !s.id().equals(refused.getId())), eq(MODEL)))
                .thenReturn(new WearProfileOutcome(Map.of(), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 3);

        assertThatThrownBy(() -> handler.run(context)).isInstanceOf(ProviderAccountException.class);

        verify(persistenceService).save(argThat(s -> s != null && s.id().equals(first.getId())), any());
        verify(persistenceService, never()).save(argThat(s -> s != null && s.id().equals(third.getId())), any());
        assertThat(context.processed()).isEqualTo(1);
        assertThat(context.errorSubjects()).isEmpty();
        assertThat(context.checkpoint()).contains(NOW + "|" + FIRST);
    }

    @Test
    void run_resumes_fromTheSavedCutoffAndCursor() {
        LocalDateTime cutoff = LocalDateTime.of(2026, 12, 16, 8, 30);
        UUID last = UUID.randomUUID();
        when(productRepository.findWearProfilableAfter(last, 5, WearProfileMode.ALL, cutoff)).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(parameters(null, "ALL"), 5)
                .withCheckpoint(cutoff + "|" + last);

        handler.run(context);

        verify(productRepository).findWearProfilableAfter(last, 5, WearProfileMode.ALL, cutoff);
    }

    @Test
    void run_anUnreadableCheckpoint_startsOverWithANewCutoff() {
        when(productRepository.findWearProfilableAfter(FIRST, 5, WearProfileMode.NEW, NOW)).thenReturn(List.of());

        handler.run(new RecordingJobContext(parameters(null, null), 5).withCheckpoint("PRODUCTS:abc"));

        verify(productRepository).findWearProfilableAfter(FIRST, 5, WearProfileMode.NEW, NOW);
    }

    @Test
    void run_theLimit_capsTheChunkAndStopsWhenReached() {
        Product only = product();
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.NEW, NOW)).thenReturn(List.of(only));
        when(wearProfileService.profile(any(), eq(MODEL))).thenReturn(new WearProfileOutcome(Map.of(), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(1, null), 1);

        handler.run(context);

        verify(productRepository).findWearProfilableAfter(FIRST, 1, WearProfileMode.NEW, NOW);
        verify(productRepository, never()).findWearProfilableAfter(eq(only.getId()), anyInt(), any(WearProfileMode.class), any());
    }

    @Test
    void run_largerThanAChunk_pagesByTheLastId() {
        Product first = product();
        Product second = product();
        CatalogWearProfileProperties oneAtATime = new CatalogWearProfileProperties(1, 1);
        handler = new WearProfileJobHandler(productRepository, wearProfileService, persistenceService,
                META_CODEC, aiModelSelection, decisionModelClient, oneAtATime, CLOCK, ChunkedJobRunners.create());
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.NEW, NOW)).thenReturn(List.of(first));
        when(productRepository.findWearProfilableAfter(first.getId(), 1, WearProfileMode.NEW, NOW)).thenReturn(List.of(second));
        when(wearProfileService.profile(any(), eq(MODEL))).thenReturn(new WearProfileOutcome(Map.of(), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 2);

        handler.run(context);

        assertThat(context.processed()).isEqualTo(2);
        assertThat(context.progressReports()).isEqualTo(2);
    }

    @Test
    void run_cancelBetweenChunks_stopsBeforeTheNextChunk() {
        Product first = product();
        handler = new WearProfileJobHandler(productRepository, wearProfileService, persistenceService,
                META_CODEC, aiModelSelection, decisionModelClient, new CatalogWearProfileProperties(1, 1), CLOCK, ChunkedJobRunners.create());
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.NEW, NOW)).thenReturn(List.of(first));
        when(wearProfileService.profile(any(), eq(MODEL))).thenReturn(new WearProfileOutcome(Map.of(), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, null), 50).cancelAfterReports(1);

        handler.run(context);

        verify(productRepository, never()).findWearProfilableAfter(eq(first.getId()), anyInt(), any(WearProfileMode.class), any());
    }

    @Test
    void validate_anUnknownMode_isAFieldError() {
        Map<String, String> errors = new HashMap<>();

        handler.validate(parameters(null, "EVERYTHING"), errors);

        assertThat(errors).containsEntry("mode", "must be one of NEW, RULES or ALL");
    }

    @Test
    void validate_noModeOrAKnownMode_isAccepted() {
        Map<String, String> errors = new HashMap<>();

        handler.validate(parameters(null, null), errors);
        handler.validate(parameters(null, "RULES"), errors);
        handler.validate(parameters(null, "ALL"), errors);

        assertThat(errors).isEmpty();
    }

    @Test
    void total_followsTheMode() {
        when(productRepository.countWearProfilable(WearProfileMode.RULES, NOW)).thenReturn(1_200L);

        assertThat(handler.total(parameters(null, "RULES"))).isEqualTo(1_200);
    }

    @Test
    void run_rulesMode_neverAsksTheJudgeAndSkipsTheWriteWhenNothingChanged() {
        Product unchanged = product();
        unchanged.setWarmth(Warmth.LIGHT);
        unchanged.setWearProfileMeta("{\"warmth\":{\"source\":\"RULE\"}}");
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.RULES, NOW))
                .thenReturn(List.of(unchanged));
        when(wearProfileService.reapplyRules(any())).thenReturn(new WearProfileOutcome(Map.of(
                WearAttribute.WARMTH, WearValue.rule(Warmth.LIGHT)), false, 0, 0));
        RecordingJobContext context = new RecordingJobContext(parameters(null, "RULES"), 1);

        handler.run(context);

        verify(wearProfileService, never()).profile(any(), any());
        verify(aiModelSelection, never()).classifierModel();
        verify(persistenceService, never()).save(any(), any());
        assertThat(context.summary()).containsEntry(WearProfileJobHandler.PROFILED, 1L)
                .doesNotContainKey(WearProfileJobHandler.CHANGED)
                .doesNotContainKey(WearProfileJobHandler.JUDGE_CALLS);
    }

    @Test
    void run_rulesMode_savesAndCountsAProductWhoseValueChanged() {
        Product party = product();
        party.setFormalityLevel(FormalityLevel.CASUAL);
        party.setWearProfileMeta("{\"formalityLevel\":{\"source\":\"KEYWORD\"}}");
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.RULES, NOW)).thenReturn(List.of(party));
        when(wearProfileService.reapplyRules(argThat(subject -> subject != null
                && subject.current().get(WearAttribute.FORMALITY_LEVEL).equals(WearValue.keyword(FormalityLevel.CASUAL)))))
                .thenReturn(new WearProfileOutcome(Map.of(
                        WearAttribute.FORMALITY_LEVEL, WearValue.rule(FormalityLevel.SMART)), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, "RULES"), 1);

        handler.run(context);

        verify(persistenceService).save(any(), eq(Map.of(WearAttribute.FORMALITY_LEVEL,
                WearValue.rule(FormalityLevel.SMART))));
        assertThat(context.summary()).containsEntry(WearProfileJobHandler.CHANGED, 1L)
                .containsEntry(WearProfileJobHandler.PROFILED, 1L);
    }

    @Test
    void run_rulesMode_aSourceOnlyChange_isSavedButNotCountedAsChanged() {
        Product product = product();
        product.setWarmth(Warmth.LIGHT);
        product.setWearProfileMeta("{\"warmth\":{\"source\":\"KEYWORD\"}}");
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.RULES, NOW)).thenReturn(List.of(product));
        when(wearProfileService.reapplyRules(any())).thenReturn(new WearProfileOutcome(Map.of(
                WearAttribute.WARMTH, WearValue.rule(Warmth.LIGHT)), false, 0, 0));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, "RULES"), 1);

        handler.run(context);

        verify(persistenceService).save(any(), any());
        assertThat(context.summary()).doesNotContainKey(WearProfileJobHandler.CHANGED);
    }

    @Test
    void run_allMode_asksTheJudgeWithTheStoredValuesOnTheSubject() {
        Product manual = product();
        manual.setWarmth(Warmth.HEAVY);
        manual.setWearProfileMeta("{\"warmth\":{\"source\":\"MANUAL\"}}");
        when(productRepository.findWearProfilableAfter(FIRST, 1, WearProfileMode.ALL, NOW)).thenReturn(List.of(manual));
        when(wearProfileService.profile(argThat(subject -> subject != null
                && subject.current().get(WearAttribute.WARMTH).equals(WearValue.manual(Warmth.HEAVY))), eq(MODEL)))
                .thenReturn(new WearProfileOutcome(Map.of(WearAttribute.WARMTH, WearValue.manual(Warmth.HEAVY)),
                        true, 500, 3));
        when(persistenceService.save(any(), any())).thenReturn(true);
        RecordingJobContext context = new RecordingJobContext(parameters(null, "ALL"), 1);

        handler.run(context);

        assertThat(context.summary()).containsEntry(WearProfileJobHandler.PROFILED, 1L)
                .containsEntry("bySource.warmth.manual", 1L)
                .doesNotContainKey(WearProfileJobHandler.CHANGED);
    }

    private static Product product() {
        return Product.builder().id(UUID.randomUUID()).externalId(UUID.randomUUID().toString())
                .articleType("Tshirts").garmentRole(GarmentRole.TOP).description("A white t-shirt").build();
    }

    private static JobParameters parameters(Integer limit, String mode) {
        return new JobParameters(limit, null, null, null, null, null, null, mode);
    }
}
