package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductSearchService;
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
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.AiPromptQueryStatus;
import com.sewlect.outfit.enums.OutfitSource;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.properties.OutfitDiversityProperties;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import com.sewlect.outfit.support.OutfitItemSetHasher;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Vector;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.verifyNoMoreInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PromptOutfitGenerationServiceTest {

    @Mock
    private PromptExtractionService promptExtractionService;

    @Mock
    private PromptQueryEmbeddingService promptQueryEmbeddingService;

    @Mock
    private ProductSearchService productSearchService;

    @Mock
    private OutfitCompatibilityScorer outfitCompatibilityScorer;

    @Mock
    private OutfitPersistenceService outfitPersistenceService;

    @Mock
    private UserProfileQueryService userProfileQueryService;

    @Mock
    private AiPromptQueryService aiPromptQueryService;

    private OutfitGenderFilterResolver outfitGenderFilterResolver;
    private OutfitItemSetHasher outfitItemSetHasher;
    private BudgetCeilingResolver budgetCeilingResolver;
    private OutfitDiversityProperties diversityProperties;
    private PromptOutfitGenerationService service;

    private final UUID userId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        outfitGenderFilterResolver = new OutfitGenderFilterResolver();
        outfitItemSetHasher = new OutfitItemSetHasher();
        OutfitGenerationProperties generationProperties = new OutfitGenerationProperties(
                50, 500, new BigDecimal("0.10"), 15, 3);
        budgetCeilingResolver = new BudgetCeilingResolver(generationProperties);
        diversityProperties = new OutfitDiversityProperties(3);
        service = serviceWith(new OutfitPromptProperties(2, 3, 200, 200, 50, "simple everyday outfit"));

        lenient().when(aiPromptQueryService.logSuccess(any(), any(), any(), anyBoolean(), any(), any()))
                .thenAnswer(invocation -> AiPromptQuery.builder().id(UUID.randomUUID()).build());
        lenient().when(aiPromptQueryService.logFailure(any(), any(), any()))
                .thenAnswer(invocation -> AiPromptQuery.builder().id(UUID.randomUUID()).build());
    }

    @Test
    void execute_extractionFails_logsFailureAndReturnsAFailedOutcomeWithoutTouchingPersistence() {
        ExternalServiceException failure = new ExternalServiceException("DeepInfra prompt extraction failed: boom");
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.MALE, new BigDecimal("200")));
        when(promptExtractionService.extract("bad prompt")).thenThrow(failure);

        PromptQueryOutcome outcome = service.execute(userId, "bad prompt", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).isEqualTo(failure.getMessage());
        verify(aiPromptQueryService).logFailure(userId, "bad prompt", failure.getMessage());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(outfitPersistenceService);
    }

    @Test
    void execute_noCandidatesForAnySlot_failsWithoutAnyFallbackSearch() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("200")));
        when(promptExtractionService.extract("nothing matches")).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        when(productSearchService.findNearest(any(), any(), any(), any(), anyInt())).thenReturn(List.of());

        PromptQueryOutcome outcome = service.execute(userId, "nothing matches", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).contains("No viable product combination");
        assertThat(outcome.outfits()).isEmpty();
        verify(aiPromptQueryService).logFailure(eq(userId), eq("nothing matches"), any());
        verify(promptExtractionService).extract("nothing matches");
        verifyNoMoreInteractions(promptExtractionService);
        verify(promptQueryEmbeddingService, times(1)).embedAll(any());
        verifyNoInteractions(outfitPersistenceService);
    }

    @Test
    void execute_successfulPrompt_persistsMatchingItemsAndLogsATailoredSuccess() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.MALE, new BigDecimal("200")));
        StructuredPromptQuery query = singleTopBottomFootwearQuery();
        when(promptExtractionService.extract("smart casual")).thenReturn(query);
        stubEmbeddings();
        Product top = productWithRole(GarmentRole.TOP);
        Product bottom = productWithRole(GarmentRole.BOTTOM);
        Product shoes = productWithRole(GarmentRole.FOOTWEAR);
        when(productSearchService.findNearest(eq(GarmentRole.TOP), any(), any(), any(), anyInt()))
                .thenReturn(List.of(top));
        when(productSearchService.findNearest(eq(GarmentRole.BOTTOM), any(), any(), any(), anyInt()))
                .thenReturn(List.of(bottom));
        when(productSearchService.findNearest(eq(GarmentRole.FOOTWEAR), any(), any(), any(), anyInt()))
                .thenReturn(List.of(shoes));
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.8"));
        UUID outfitId = UUID.randomUUID();
        Outfit outfit = Outfit.builder().id(outfitId).build();
        when(outfitPersistenceService.saveOrReuseBatch(any())).thenReturn(List.of(outfit));

        PromptQueryOutcome outcome = service.execute(userId, "smart casual", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.SUCCESS);
        assertThat(outcome.outfits()).containsExactly(outfit);
        ArgumentCaptor<List<OutfitPersistenceService.PersistenceCandidate>> candidatesCaptor =
                ArgumentCaptor.forClass(List.class);
        verify(outfitPersistenceService).saveOrReuseBatch(candidatesCaptor.capture());
        List<OutfitPersistenceService.PersistenceCandidate> candidates = candidatesCaptor.getValue();
        assertThat(candidates).hasSize(1);
        assertThat(candidates.get(0).products()).containsExactlyInAnyOrder(top, bottom, shoes);
        assertThat(candidates.get(0).source()).isEqualTo(OutfitSource.AI_PROMPT);
        verify(aiPromptQueryService).logSuccess(userId, "smart casual", query, true, PromptSearchBasis.TAILORED,
                List.of(outfitId));
        verify(aiPromptQueryService, never()).logFailure(any(), any(), any());
        ArgumentCaptor<Set<String>> gendersCaptor = ArgumentCaptor.forClass(Set.class);
        verify(productSearchService).findNearest(eq(GarmentRole.TOP), gendersCaptor.capture(), any(), any(), anyInt());
        assertThat(gendersCaptor.getValue()).containsExactlyInAnyOrder("Men", "Unisex");
    }

    @Test
    void execute_extractionMarkedGeneric_failsWithoutSearchingOrLoggingASuccess() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        StructuredPromptQuery query = new StructuredPromptQuery(singleTopBottomFootwearQuery().blueprints(), true);
        when(promptExtractionService.extract("asdf qwer")).thenReturn(query);

        PromptQueryOutcome outcome = service.execute(userId, "asdf qwer", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.outfits()).isEmpty();
        assertThat(outcome.errorMessage()).contains("generic outfits");
        verify(aiPromptQueryService).logFailure(eq(userId), eq("asdf qwer"), any());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(promptQueryEmbeddingService, productSearchService, outfitPersistenceService);
    }

    @Test
    void execute_inferredExtractionMarkedGeneric_alsoFails() {
        when(promptExtractionService.extractWithInferredFilters("asdf qwer")).thenReturn(new PromptInferredQuery(
                singleTopBottomFootwearQuery().blueprints(), Set.of("Men"), null, true));

        PromptQueryOutcome outcome = service.execute(userId, "asdf qwer", false);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        verifyNoInteractions(promptQueryEmbeddingService, outfitPersistenceService);
    }

    @Test
    void execute_batchPersistenceLosesARace_retriesExactlyOnce() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        StructuredPromptQuery query = singleTopBottomFootwearQuery();
        when(promptExtractionService.extract(anyString())).thenReturn(query);
        stubEmbeddings();
        stubAllSlotCandidates();
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.7"));
        UUID outfitId = UUID.randomUUID();
        Outfit outfit = Outfit.builder().id(outfitId).build();
        when(outfitPersistenceService.saveOrReuseBatch(any()))
                .thenThrow(new DataIntegrityViolationException("duplicate key value violates uq item_set_hash"))
                .thenReturn(List.of(outfit));

        PromptQueryOutcome outcome = service.execute(userId, "retry me", true);

        assertThat(outcome.outfits()).containsExactly(outfit);
        verify(outfitPersistenceService, times(2)).saveOrReuseBatch(any());
        verify(aiPromptQueryService).logSuccess(userId, "retry me", query, true, PromptSearchBasis.TAILORED,
                List.of(outfitId));
    }

    @Test
    void execute_batchPersistenceFailsTwice_failsRatherThanRetryingForever() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        stubAllSlotCandidates();
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.7"));
        DataIntegrityViolationException second = new DataIntegrityViolationException("duplicate key again");
        when(outfitPersistenceService.saveOrReuseBatch(any()))
                .thenThrow(new DataIntegrityViolationException("duplicate key"))
                .thenThrow(second);

        PromptQueryOutcome outcome = service.execute(userId, "always racing", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.errorMessage()).isEqualTo(second.getMessage());
        verify(outfitPersistenceService, times(2)).saveOrReuseBatch(any());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verify(aiPromptQueryService, times(1)).logFailure(userId, "always racing", second.getMessage());
    }

    @Test
    void execute_respectsBudgetCeilingWhenQueryingCandidates() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("100")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        stubAllSlotCandidates();
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.7"));
        stubBatchPersistence();

        service.execute(userId, "anything", true);

        ArgumentCaptor<BigDecimal> ceilingCaptor = ArgumentCaptor.forClass(BigDecimal.class);
        verify(productSearchService).findNearest(eq(GarmentRole.TOP), any(), ceilingCaptor.capture(), any(), anyInt());
        assertThat(ceilingCaptor.getValue()).isEqualByComparingTo(new BigDecimal("110.00"));
    }

    @Test
    void execute_multipleBlueprints_returnsBothRankedWithHighestScoreFirst() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        OutfitBlueprint topBottomBlueprint = new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.TOP, "a shirt"),
                new SlotDescription(GarmentRole.BOTTOM, "trousers"),
                new SlotDescription(GarmentRole.FOOTWEAR, "shoes")));
        OutfitBlueprint fullBodyBlueprint = new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.FULL_BODY, "a dress"),
                new SlotDescription(GarmentRole.FOOTWEAR, "heels")));
        StructuredPromptQuery query = new StructuredPromptQuery(List.of(topBottomBlueprint, fullBodyBlueprint), false);
        when(promptExtractionService.extract(anyString())).thenReturn(query);
        stubEmbeddings();
        Product top = productWithRole(GarmentRole.TOP);
        Product bottom = productWithRole(GarmentRole.BOTTOM);
        Product topBottomShoes = productWithRole(GarmentRole.FOOTWEAR);
        Product dress = productWithRole(GarmentRole.FULL_BODY);
        Product heels = productWithRole(GarmentRole.FOOTWEAR);
        when(productSearchService.findNearest(eq(GarmentRole.TOP), any(), any(), any(), anyInt()))
                .thenReturn(List.of(top));
        when(productSearchService.findNearest(eq(GarmentRole.BOTTOM), any(), any(), any(), anyInt()))
                .thenReturn(List.of(bottom));
        when(productSearchService.findNearest(eq(GarmentRole.FULL_BODY), any(), any(), any(), anyInt()))
                .thenReturn(List.of(dress));
        when(productSearchService.findNearest(eq(GarmentRole.FOOTWEAR), any(), any(), any(), anyInt()))
                .thenReturn(List.of(topBottomShoes))
                .thenReturn(List.of(heels));
        List<Product> topBottomCombination = List.of(top, bottom, topBottomShoes);
        List<Product> fullBodyCombination = List.of(dress, heels);
        when(outfitCompatibilityScorer.score(topBottomCombination)).thenReturn(breakdown("0.6"));
        when(outfitCompatibilityScorer.score(fullBodyCombination)).thenReturn(breakdown("0.9"));
        Outfit topBottomOutfit = Outfit.builder().id(UUID.randomUUID()).build();
        Outfit fullBodyOutfit = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(any())).thenAnswer(invocation -> {
            List<OutfitPersistenceService.PersistenceCandidate> candidates = invocation.getArgument(0);
            return candidates.stream()
                    .map(candidate -> candidate.products().contains(dress) ? fullBodyOutfit : topBottomOutfit)
                    .toList();
        });

        PromptQueryOutcome outcome = service.execute(userId, "give me two options", true);

        assertThat(outcome.outfits()).containsExactly(fullBodyOutfit, topBottomOutfit);
        verify(aiPromptQueryService).logSuccess(userId, "give me two options", query, true,
                PromptSearchBasis.TAILORED, List.of(fullBodyOutfit.getId(), topBottomOutfit.getId()));
        ArgumentCaptor<List<OutfitPersistenceService.PersistenceCandidate>> candidatesCaptor =
                ArgumentCaptor.forClass(List.class);
        verify(outfitPersistenceService).saveOrReuseBatch(candidatesCaptor.capture());
        assertThat(candidatesCaptor.getValue()).extracting(OutfitPersistenceService.PersistenceCandidate::products)
                .containsExactly(fullBodyCombination, topBottomCombination);
    }

    @Test
    void execute_moreCombinationsThanBatchSize_returnsOnlyTopBatchSize() {
        service = serviceWith(new OutfitPromptProperties(2, 3, 200, 200, 1, "simple everyday outfit"));
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        when(productSearchService.findNearest(eq(GarmentRole.TOP), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.TOP), productWithRole(GarmentRole.TOP)));
        when(productSearchService.findNearest(eq(GarmentRole.BOTTOM), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.BOTTOM)));
        when(productSearchService.findNearest(eq(GarmentRole.FOOTWEAR), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.FOOTWEAR)));
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.5"));
        stubBatchPersistence();

        PromptQueryOutcome outcome = service.execute(userId, "two tops to choose from", true);

        assertThat(outcome.outfits()).hasSize(1);
    }

    @Test
    void execute_moreScoredCombinationsThanDiversityCapAllows_neverExceedsMaxRepetitionsPerProduct() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        Product shoes = productWithRole(GarmentRole.FOOTWEAR);
        when(productSearchService.findNearest(eq(GarmentRole.TOP), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.TOP), productWithRole(GarmentRole.TOP)));
        when(productSearchService.findNearest(eq(GarmentRole.BOTTOM), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.BOTTOM), productWithRole(GarmentRole.BOTTOM)));
        when(productSearchService.findNearest(eq(GarmentRole.FOOTWEAR), any(), any(), any(), anyInt()))
                .thenReturn(List.of(shoes));
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.5"));
        stubBatchPersistence();

        service.execute(userId, "two tops two bottoms", true);

        ArgumentCaptor<List<OutfitPersistenceService.PersistenceCandidate>> candidatesCaptor =
                ArgumentCaptor.forClass(List.class);
        verify(outfitPersistenceService).saveOrReuseBatch(candidatesCaptor.capture());
        long shoesUsageCount = candidatesCaptor.getValue().stream()
                .map(OutfitPersistenceService.PersistenceCandidate::products)
                .flatMap(List::stream)
                .filter(product -> product.getId().equals(shoes.getId()))
                .count();
        assertThat(shoesUsageCount).isLessThanOrEqualTo(3);
    }

    @Test
    void execute_success_returnsTheSuccessRowsIdAndThePersistedOutfitsInRankOrder() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        stubEmbeddings();
        stubAllSlotCandidates();
        when(outfitCompatibilityScorer.score(any())).thenReturn(breakdown("0.7"));
        Outfit persisted = Outfit.builder().id(UUID.randomUUID()).build();
        when(outfitPersistenceService.saveOrReuseBatch(any())).thenReturn(List.of(persisted));
        UUID queryId = UUID.randomUUID();
        when(aiPromptQueryService.logSuccess(any(), any(), any(), anyBoolean(), any(), any()))
                .thenReturn(AiPromptQuery.builder().id(queryId).build());

        PromptQueryOutcome outcome = service.execute(userId, "smart casual", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.SUCCESS);
        assertThat(outcome.queryId()).isEqualTo(queryId);
        assertThat(outcome.errorMessage()).isNull();
        assertThat(outcome.outfits()).containsExactly(persisted);
        verify(aiPromptQueryService, never()).logFailure(any(), any(), any());
    }

    @Test
    void execute_unexpectedRuntimeFailure_isLoggedOnceAndReturnedAsAFailedOutcome() {
        when(userProfileQueryService.getById(userId)).thenReturn(profileWith(Sex.OTHER, new BigDecimal("300")));
        when(promptExtractionService.extract(anyString())).thenReturn(singleTopBottomFootwearQuery());
        when(promptQueryEmbeddingService.embedAll(any())).thenThrow(new IllegalStateException("embedding model not found"));
        UUID failureId = UUID.randomUUID();
        when(aiPromptQueryService.logFailure(userId, "summer wedding", "embedding model not found"))
                .thenReturn(AiPromptQuery.builder().id(failureId).build());

        PromptQueryOutcome outcome = service.execute(userId, "summer wedding", true);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        assertThat(outcome.queryId()).isEqualTo(failureId);
        assertThat(outcome.errorMessage()).isEqualTo("embedding model not found");
        assertThat(outcome.outfits()).isEmpty();
        verify(aiPromptQueryService, times(1)).logFailure(any(), any(), any());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(outfitPersistenceService);
    }

    @Test
    void execute_inferredFiltersPathFailure_isAlsoLoggedExactlyOnce() {
        when(promptExtractionService.extractWithInferredFilters("for my brother"))
                .thenThrow(new ExternalServiceException("DeepInfra prompt extraction failed: timeout"));

        PromptQueryOutcome outcome = service.execute(userId, "for my brother", false);

        assertThat(outcome.status()).isEqualTo(AiPromptQueryStatus.FAILED);
        verify(aiPromptQueryService, times(1))
                .logFailure(userId, "for my brother", "DeepInfra prompt extraction failed: timeout");
        verifyNoInteractions(userProfileQueryService);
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
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
        verifyNoInteractions(outfitPersistenceService);
    }

    @Test
    void buildOutfits_noCandidates_returnsEmptyWithoutPersistingOrLogging() {
        stubEmbeddings();
        when(productSearchService.findNearest(any(), any(), any(), any(), anyInt())).thenReturn(List.of());

        Optional<List<Outfit>> outfits = service.buildOutfits(singleTopBottomFootwearQuery().blueprints(),
                Set.of("Men", "Unisex"), new BigDecimal("100"));

        assertThat(outfits).isEmpty();
        verifyNoInteractions(outfitPersistenceService, aiPromptQueryService);
    }

    @Test
    void buildOutfits_sameDescriptionInSeveralSlots_isEmbeddedOnlyOnce() {
        List<OutfitBlueprint> blueprints = List.of(
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.TOP, "asdf"),
                        new SlotDescription(GarmentRole.BOTTOM, "asdf"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "asdf"))),
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.FULL_BODY, "asdf"),
                        new SlotDescription(GarmentRole.FOOTWEAR, "asdf"))));
        stubEmbeddings();
        when(productSearchService.findNearest(any(), any(), any(), any(), anyInt())).thenReturn(List.of());

        service.buildOutfits(blueprints, Set.of("Men"), new BigDecimal("100"));

        verify(promptQueryEmbeddingService).embedAll(List.of("asdf"));
    }

    private PromptOutfitGenerationService serviceWith(OutfitPromptProperties promptProperties) {
        return new PromptOutfitGenerationService(
                promptExtractionService, promptQueryEmbeddingService, productSearchService,
                outfitCompatibilityScorer, outfitGenderFilterResolver, outfitItemSetHasher,
                new OutfitBatchPersistenceService(outfitPersistenceService), userProfileQueryService,
                aiPromptQueryService, budgetCeilingResolver, promptProperties, diversityProperties);
    }

    private StructuredPromptQuery singleTopBottomFootwearQuery() {
        return new StructuredPromptQuery(List.of(new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.TOP, "a shirt"),
                new SlotDescription(GarmentRole.BOTTOM, "trousers"),
                new SlotDescription(GarmentRole.FOOTWEAR, "shoes")))), false);
    }

    private void stubAllSlotCandidates() {
        when(productSearchService.findNearest(eq(GarmentRole.TOP), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.TOP)));
        when(productSearchService.findNearest(eq(GarmentRole.BOTTOM), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.BOTTOM)));
        when(productSearchService.findNearest(eq(GarmentRole.FOOTWEAR), any(), any(), any(), anyInt()))
                .thenReturn(List.of(productWithRole(GarmentRole.FOOTWEAR)));
    }

    private void stubBatchPersistence() {
        when(outfitPersistenceService.saveOrReuseBatch(any())).thenAnswer(invocation -> {
            List<OutfitPersistenceService.PersistenceCandidate> candidates = invocation.getArgument(0);
            return candidates.stream().map(candidate -> Outfit.builder().id(UUID.randomUUID()).build()).toList();
        });
    }

    private void stubEmbeddings() {
        when(promptQueryEmbeddingService.embedAll(any())).thenAnswer(invocation ->
                invocation.<List<String>>getArgument(0).stream()
                        .map(description -> Vector.of(new float[]{1f, 0f, 0f}))
                        .toList());
    }

    private UserProfile profileWith(Sex sex, BigDecimal budget) {
        return UserProfile.builder().userId(userId).sex(sex).averageBudgetPerOutfit(budget).build();
    }

    private Product productWithRole(GarmentRole role) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .basePrice(new BigDecimal("40"))
                .productDisplayName("Product")
                .imageUrl("https://example.com/product.jpg")
                .build();
    }

    private CompatibilityScoreBreakdown breakdown(String finalScore) {
        BigDecimal score = new BigDecimal(finalScore);
        return new CompatibilityScoreBreakdown(score, score, score, score, score);
    }
}
