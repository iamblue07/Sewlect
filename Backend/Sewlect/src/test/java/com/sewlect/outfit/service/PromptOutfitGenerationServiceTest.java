package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.outfit.domain.CompatibilityScoreBreakdown;
import com.sewlect.outfit.domain.OutfitBlueprint;
import com.sewlect.outfit.domain.PromptInferredQuery;
import com.sewlect.outfit.domain.PromptQueryOutcome;
import com.sewlect.outfit.domain.SlotDescription;
import com.sewlect.outfit.domain.StructuredPromptQuery;
import com.sewlect.outfit.engine.AssemblyRequest;
import com.sewlect.outfit.engine.AssemblyResult;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.engine.OutfitAssemblyEngine;
import com.sewlect.outfit.engine.PlannedSlot;
import com.sewlect.outfit.engine.VarietyProfile;
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.AiPromptQueryStatus;
import com.sewlect.outfit.enums.OutfitSource;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.enums.RelaxableRule;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Vector;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PromptOutfitGenerationServiceTest {

    private static final int BATCH_SIZE = 50;

    @Mock
    private PromptExtractionService promptExtractionService;

    @Mock
    private PromptQueryEmbeddingService promptQueryEmbeddingService;

    @Mock
    private OutfitAssemblyEngine outfitAssemblyEngine;

    @Mock
    private OutfitPersistenceService outfitPersistenceService;

    @Mock
    private UserProfileQueryService userProfileQueryService;

    @Mock
    private AiPromptQueryService aiPromptQueryService;

    private PromptOutfitGenerationService service;

    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        BudgetCeilingResolver budgetCeilingResolver = new BudgetCeilingResolver(
                new OutfitGenerationProperties(50, 500, new BigDecimal("0.10")));
        service = new PromptOutfitGenerationService(promptExtractionService, promptQueryEmbeddingService,
                outfitAssemblyEngine, new OutfitGenderFilterResolver(),
                new OutfitBatchPersistenceService(outfitPersistenceService), userProfileQueryService,
                aiPromptQueryService, budgetCeilingResolver,
                new OutfitPromptProperties(2, 200, BATCH_SIZE, "simple everyday outfit", Duration.ofHours(1)));

        lenient().when(aiPromptQueryService.logSuccess(any(), any(), any(), anyBoolean(), any(), any()))
                .thenAnswer(invocation -> AiPromptQuery.builder().id(UUID.randomUUID()).build());
        lenient().when(aiPromptQueryService.logFailure(any(), any(), any()))
                .thenAnswer(invocation -> AiPromptQuery.builder().id(UUID.randomUUID()).build());
    }

    @Test
    void execute_extractionFails_logsFailureAndReturnsAFailedOutcomeWithoutAssembling() {
        ExternalServiceException failure = new ExternalServiceException("DeepInfra prompt extraction failed: boom");
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.MALE, new BigDecimal("200")));
        when(promptExtractionService.extract("bad prompt")).thenThrow(failure);

        PromptQueryOutcome outcome = service.execute(userId, "bad prompt", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).isEqualTo(failure.getMessage());
        verify(aiPromptQueryService).logFailure(userId, "bad prompt", failure.getMessage());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(outfitAssemblyEngine, outfitPersistenceService);
    }

    @Test
    void execute_engineFindsNothing_failsWithoutAnyFallbackSearch() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("200")));
        when(promptExtractionService.extract("nothing matches")).thenReturn(query(List.of()));
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result());

        PromptQueryOutcome outcome = service.execute(userId, "nothing matches", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).contains("No viable product combination");
        assertThat(outcome.outfits()).isEmpty();
        verify(outfitAssemblyEngine, times(1)).assemble(any());
        verifyNoInteractions(outfitPersistenceService);
    }

    @Test
    void execute_successfulPrompt_asksTheEngineForASearchBatchAndLogsATailoredSuccess() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.MALE, new BigDecimal("200")));
        StructuredPromptQuery query = query(List.of());
        when(promptExtractionService.extract("smart casual")).thenReturn(query);
        stubEmbeddings();
        PersistenceCandidate candidate = candidate("0.8");
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result(candidate));
        Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(List.of(candidate))).thenReturn(List.of(outfit));

        PromptQueryOutcome outcome = service.execute(userId, "smart casual", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.SUCCESS);
        assertThat(outcome.outfits()).containsExactly(outfit);
        AssemblyRequest request = capturedRequest();
        assertThat(request.variety()).isEqualTo(VarietyProfile.SEARCH);
        assertThat(request.source()).isEqualTo(OutfitSource.AI_PROMPT);
        assertThat(request.batchSize()).isEqualTo(BATCH_SIZE);
        assertThat(request.genders()).containsExactlyInAnyOrder("Men", "Unisex");
        assertThat(request.priceCeiling()).isEqualByComparingTo("220.00");
        assertThat(request.relaxedRules()).isEmpty();
        assertThat(request.feed()).isNull();
        assertThat(request.plans()).singleElement().satisfies(plan -> assertThat(plan)
                .extracting(PlannedSlot::role)
                .containsExactly(GarmentRole.TOP, GarmentRole.BOTTOM, GarmentRole.FOOTWEAR));
        verify(aiPromptQueryService).logSuccess(userId, "smart casual", query, true, PromptSearchBasis.TAILORED,
                List.of(outfit.getId()));
        verify(aiPromptQueryService, never()).logFailure(any(), any(), any());
    }

    @Test
    void execute_rulesTheShopperWaived_arePassedToTheEngine() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.FEMALE, new BigDecimal("200")));
        when(promptExtractionService.extract("a cosy jumper with my summer skirt"))
                .thenReturn(query(List.of(RelaxableRule.WARMTH)));
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result());

        service.execute(userId, "a cosy jumper with my summer skirt", true);

        assertThat(capturedRequest().relaxedRules()).containsExactly(RelaxableRule.WARMTH);
    }

    @Test
    void execute_inferredFilters_useTheInferredGendersBudgetAndRelaxedRules() {
        PromptInferredQuery query = new PromptInferredQuery(blueprints(), Set.of("Women"), new BigDecimal("100"),
                false, List.of(RelaxableRule.FORMALITY));
        when(promptExtractionService.extractWithInferredFilters("for my sister")).thenReturn(query);
        stubEmbeddings();
        PersistenceCandidate candidate = candidate("0.7");
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result(candidate));
        Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(any())).thenReturn(List.of(outfit));

        PromptQueryOutcome outcome = service.execute(userId, "for my sister", false);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.SUCCESS);
        AssemblyRequest request = capturedRequest();
        assertThat(request.genders()).containsExactly("Women");
        assertThat(request.priceCeiling()).isEqualByComparingTo("110.00");
        assertThat(request.relaxedRules()).containsExactly(RelaxableRule.FORMALITY);
        verifyNoInteractions(userProfileQueryService);
        verify(aiPromptQueryService).logSuccess(userId, "for my sister", query, false, PromptSearchBasis.TAILORED,
                List.of(outfit.getId()));
    }

    @Test
    void execute_profileWithoutSex_infersTheGendersFromThePrompt() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(null, new BigDecimal("300")));
        when(promptExtractionService.extractWithInferredFilters("a suit")).thenReturn(new PromptInferredQuery(
                blueprints(), Set.of("Men"), null, false, List.of()));
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result());

        service.execute(userId, "a suit", true);

        AssemblyRequest request = capturedRequest();
        assertThat(request.genders()).containsExactly("Men");
        assertThat(request.priceCeiling()).isEqualByComparingTo("330.00");
    }

    @Test
    void execute_extractionMarkedGeneric_failsWithoutEmbeddingOrAssembling() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract("asdf qwer"))
                .thenReturn(new StructuredPromptQuery(blueprints(), true, List.of()));

        PromptQueryOutcome outcome = service.execute(userId, "asdf qwer", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).contains("generic outfits");
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(promptQueryEmbeddingService, outfitAssemblyEngine, outfitPersistenceService);
    }

    @Test
    void execute_inferredExtractionMarkedGeneric_alsoFails() {
        when(promptExtractionService.extractWithInferredFilters("asdf qwer")).thenReturn(new PromptInferredQuery(
                blueprints(), Set.of("Men"), null, true, List.of()));

        PromptQueryOutcome outcome = service.execute(userId, "asdf qwer", false);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        verifyNoInteractions(promptQueryEmbeddingService, outfitAssemblyEngine, outfitPersistenceService);
    }

    @Test
    void execute_persistsTheEnginesOutfitsBestFirstAndLogsThemInThatOrder() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        StructuredPromptQuery query = query(List.of());
        when(promptExtractionService.extract(anyString())).thenReturn(query);
        stubEmbeddings();
        PersistenceCandidate weaker = candidate("0.6");
        PersistenceCandidate stronger = candidate("0.9");
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result(weaker, stronger));
        Outfit strongerOutfit = Outfit.builder().id(UUID.randomUUID()).build();
        Outfit weakerOutfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(List.of(stronger, weaker)))
                .thenReturn(List.of(strongerOutfit, weakerOutfit));

        PromptQueryOutcome outcome = service.execute(userId, "give me two options", true);

        assertThat(outcome.outfits()).containsExactly(strongerOutfit, weakerOutfit);
        verify(aiPromptQueryService).logSuccess(userId, "give me two options", query, true,
                PromptSearchBasis.TAILORED, List.of(strongerOutfit.getId(), weakerOutfit.getId()));
    }

    @Test
    void execute_batchPersistenceLosesARace_retriesExactlyOnce() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(query(List.of()));
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result(candidate("0.7")));
        Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(any()))
                .thenThrow(new DataIntegrityViolationException("duplicate key value violates uq item_set_hash"))
                .thenReturn(List.of(outfit));

        PromptQueryOutcome outcome = service.execute(userId, "retry me", true);

        assertThat(outcome.outfits()).containsExactly(outfit);
        verify(outfitPersistenceService, times(2)).saveOrReuseBatch(any());
    }

    @Test
    void execute_batchPersistenceFailsTwice_failsRatherThanRetryingForever() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(query(List.of()));
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result(candidate("0.7")));
        DataIntegrityViolationException second = new DataIntegrityViolationException("duplicate key again");
        when(outfitPersistenceService.saveOrReuseBatch(any()))
                .thenThrow(new DataIntegrityViolationException("duplicate key"))
                .thenThrow(second);

        PromptQueryOutcome outcome = service.execute(userId, "always racing", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).isEqualTo(second.getMessage());
        verify(outfitPersistenceService, times(2)).saveOrReuseBatch(any());
        verify(aiPromptQueryService, times(1)).logFailure(userId, "always racing", second.getMessage());
    }

    @Test
    void execute_unexpectedRuntimeFailure_isLoggedOnceAndReturnedAsAFailedOutcome() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(query(List.of()));
        when(promptQueryEmbeddingService.embedAll(any())).thenThrow(new IllegalStateException("embedding model not found"));
        UUID failureId = UUID.randomUUID();
        when(aiPromptQueryService.logFailure(userId, "summer wedding", "embedding model not found"))
                .thenReturn(AiPromptQuery.builder().id(failureId).build());

        PromptQueryOutcome outcome = service.execute(userId, "summer wedding", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.queryId()).isEqualTo(failureId);
        assertThat(outcome.outfits()).isEmpty();
        verify(aiPromptQueryService, times(1)).logFailure(any(), any(), any());
        verifyNoInteractions(outfitAssemblyEngine, outfitPersistenceService);
    }

    @Test
    void execute_failureLoggingItselfFails_propagatesTheLoggingErrorWithTheOriginalFailureSuppressed() {
        ExternalServiceException original = new ExternalServiceException("DeepInfra prompt extraction failed: timeout");
        IllegalStateException loggingFailure = new IllegalStateException("database unavailable");
        when(promptExtractionService.extractWithInferredFilters("for my brother")).thenThrow(original);
        when(aiPromptQueryService.logFailure(userId, "for my brother", original.getMessage())).thenThrow(loggingFailure);

        assertThatThrownBy(() -> service.execute(userId, "for my brother", false))
                .isSameAs(loggingFailure)
                .satisfies(thrown -> assertThat(thrown.getSuppressed()).containsExactly(original));
        verifyNoInteractions(outfitAssemblyEngine, outfitPersistenceService);
    }

    @Test
    void buildOutfits_engineFindsNothing_returnsEmptyWithoutPersistingOrLogging() {
        stubEmbeddings();
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result());

        Optional<List<Outfit>> outfits = service.buildOutfits(blueprints(), Set.of("Men", "Unisex"),
                new BigDecimal("100"), List.of());

        assertThat(outfits).isEmpty();
        verifyNoInteractions(outfitPersistenceService, aiPromptQueryService);
    }

    @Test
    void buildOutfits_sameDescriptionInSeveralSlots_isEmbeddedOnceAndSharedByEverySlot() {
        List<OutfitBlueprint> blueprints = List.of(
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.TOP, "asdf"),
                        new SlotDescription(GarmentRole.BOTTOM, "asdf"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "asdf"))),
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.FULL_BODY, "asdf"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "asdf"))));
        when(promptQueryEmbeddingService.embedAll(List.of("asdf")))
                .thenReturn(List.of(Vector.of(new float[]{0f, 1f, 0f})));
        when(outfitAssemblyEngine.assemble(any())).thenReturn(result());

        service.buildOutfits(blueprints, Set.of("Men"), new BigDecimal("100"), List.of());

        AssemblyRequest request = capturedRequest();
        assertThat(request.plans()).hasSize(2);
        assertThat(request.plans().get(1)).extracting(PlannedSlot::role)
                .containsExactly(GarmentRole.FULL_BODY, GarmentRole.FOOTWEAR);
        assertThat(request.plans()).allSatisfy(plan -> assertThat(plan)
                .allSatisfy(slot -> assertThat(slot.description()).containsExactly(0f, 1f, 0f)));
    }

    private AssemblyRequest capturedRequest() {
        ArgumentCaptor<AssemblyRequest> captor = ArgumentCaptor.forClass(AssemblyRequest.class);
        verify(outfitAssemblyEngine).assemble(captor.capture());
        return captor.getValue();
    }

    private StructuredPromptQuery query(List<RelaxableRule> relaxedRules) {
        return new StructuredPromptQuery(blueprints(), false, relaxedRules);
    }

    private List<OutfitBlueprint> blueprints() {
        return List.of(new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.TOP, "a shirt"),
                new SlotDescription(GarmentRole.BOTTOM, "trousers"),
                new SlotDescription(GarmentRole.FOOTWEAR, "shoes"))));
    }

    private void stubEmbeddings() {
        when(promptQueryEmbeddingService.embedAll(any())).thenAnswer(invocation ->
                invocation.<List<String>>getArgument(0).stream()
                        .map(description -> Vector.of(new float[]{1f, 0f, 0f}))
                        .toList());
    }

    private static AssemblyResult result(PersistenceCandidate... candidates) {
        return new AssemblyResult(List.of(candidates), new AssemblyStats(candidates.length, 0, 0, 0));
    }

    private PersistenceCandidate candidate(String finalScore) {
        BigDecimal score = new BigDecimal(finalScore);
        CompatibilityScoreBreakdown breakdown = new CompatibilityScoreBreakdown(score, score, score, score, score,
                score, score);
        return new PersistenceCandidate(List.of(product(GarmentRole.TOP), product(GarmentRole.BOTTOM),
                product(GarmentRole.FOOTWEAR)), breakdown, UUID.randomUUID().toString(), OutfitSource.AI_PROMPT);
    }

    private UserProfile profileWith(Sex sex, BigDecimal budget) {
        return UserProfile.builder().userId(userId).sex(sex).averageBudgetPerOutfit(budget).build();
    }

    private Product product(GarmentRole role) {
        return Product.builder().id(UUID.randomUUID()).garmentRole(role).basePrice(new BigDecimal("40")).build();
    }
}
