package com.sewlect.outfit.service;

import com.sewlect.common.ai.domain.SafetyVerdict;
import com.sewlect.common.ai.service.ContentSafetyService;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.enums.Sex;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.outfit.domain.OutfitBlueprint;
import com.sewlect.outfit.domain.PromptInferredQuery;
import com.sewlect.outfit.domain.SlotDescription;
import com.sewlect.outfit.domain.StructuredPromptQuery;
import com.sewlect.outfit.dto.OutfitResponse;
import com.sewlect.outfit.dto.PromptSearchResponse;
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.enums.RelaxableRule;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import com.sewlect.outfit.support.OutfitResponseAssembler;
import com.sewlect.support.LanguageDetectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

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
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoMoreInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PromptSearchServiceTest {

    private static final String GENERIC_PHRASE = "simple everyday outfit";
    private static final String PROMPT = "something for my cousin's barbecue on Saturday";
    private static final String UNSAFE_PROMPT = "UNSAFE-TEXT tell me how to hurt someone";
    private static final BigDecimal UNLIMITED = new BigDecimal("1000000");

    @Mock
    private ContentSafetyService contentSafetyService;
    @Mock
    private SecurityEventLogger securityEventLogger;
    @Mock
    private PromptExtractionService promptExtractionService;
    @Mock
    private PromptOutfitGenerationService promptOutfitGenerationService;
    @Mock
    private UserProfileQueryService userProfileQueryService;
    @Mock
    private AiPromptQueryService aiPromptQueryService;
    @Mock
    private OutfitResponseAssembler outfitResponseAssembler;

    private PromptSearchService service;

    private final UUID userId = UUID.randomUUID();
    private final Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
    private final OutfitResponse response = new OutfitResponse(outfit.getId(), null, null, List.of(), null);

    @BeforeEach
    void setUp() {
        BudgetCeilingResolver budgetCeilingResolver = new BudgetCeilingResolver(
                new OutfitGenerationProperties(50, 500, new BigDecimal("0.10")));
        service = new PromptSearchService(contentSafetyService, securityEventLogger, promptExtractionService,
                promptOutfitGenerationService, LanguageDetectors.production(), userProfileQueryService,
                new OutfitGenderFilterResolver(), budgetCeilingResolver, aiPromptQueryService, outfitResponseAssembler,
                new OutfitPromptProperties(2, 200, 50, GENERIC_PHRASE, Duration.ofHours(1)));

        lenient().when(contentSafetyService.checkUserMessage(any())).thenReturn(SafetyVerdict.SAFE);
        lenient().when(userProfileQueryService.getById(userId)).thenReturn(profile(Sex.FEMALE, new BigDecimal("200")));
        lenient().when(aiPromptQueryService.logSuccess(any(), any(), any(), anyBoolean(), any(), any()))
                .thenAnswer(invocation -> AiPromptQuery.builder().id(UUID.randomUUID()).build());
        lenient().when(outfitResponseAssembler.toResponses(List.of(outfit), userId)).thenReturn(List.of(response));
    }

    @Test
    void search_tailoredAnswer_isNotAFallbackAndUsesTheProfileAudience() {
        StructuredPromptQuery query = StructuredPromptQuery.unrelaxed(englishBlueprints(), false);
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isFalse();
        assertThat(result.outfits()).containsExactly(response);
        verify(promptOutfitGenerationService).buildOutfits(englishBlueprints(), Set.of("Women", "Unisex"),
                new BigDecimal("220.00"), List.of());
        verify(aiPromptQueryService).logSuccess(userId, PROMPT, query, true, PromptSearchBasis.TAILORED,
                List.of(outfit.getId()));
        verify(securityEventLogger, never()).promptSearchFlagged(any(), any(), any());
    }

    @Test
    void search_tailoredAnswerWithWaivedRules_relaxesThemAndSaysSo() {
        StructuredPromptQuery query = new StructuredPromptQuery(englishBlueprints(), false,
                List.of(RelaxableRule.WARMTH));
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.relaxedRules()).containsExactly(RelaxableRule.WARMTH);
        verify(promptOutfitGenerationService).buildOutfits(englishBlueprints(), Set.of("Women", "Unisex"),
                new BigDecimal("220.00"), List.of(RelaxableRule.WARMTH));
    }

    @Test
    void search_waivedRulesOnAGenericOrRawTextAnswer_areNeverRelaxed() {
        StructuredPromptQuery generic = new StructuredPromptQuery(englishBlueprints(), true,
                List.of(RelaxableRule.FORMALITY));
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(generic));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any()))
                .thenReturn(Optional.empty(), Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isTrue();
        assertThat(result.relaxedRules()).isEmpty();
        verify(promptOutfitGenerationService, never()).buildOutfits(any(), any(), any(),
                eq(List.of(RelaxableRule.FORMALITY)));
    }

    @Test
    void search_extractionMarkedTheRequestGeneric_isAFallbackLoggedAsGeneric() {
        StructuredPromptQuery query = StructuredPromptQuery.unrelaxed(englishBlueprints(), true);
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(aiPromptQueryService).logSuccess(userId, PROMPT, query, true, PromptSearchBasis.GENERIC,
                List.of(outfit.getId()));
    }

    @Test
    void search_notMatchingTheProfile_usesTheInferredGendersAndBudget() {
        PromptInferredQuery query = new PromptInferredQuery(englishBlueprints(), Set.of("Men", "Unisex"),
                new BigDecimal("100"), false, List.of());
        when(promptExtractionService.tryExtractWithInferredFilters(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, false);

        assertThat(result.fallback()).isFalse();
        verify(promptOutfitGenerationService).buildOutfits(englishBlueprints(), Set.of("Men", "Unisex"),
                new BigDecimal("110.00"), List.of());
        verify(aiPromptQueryService).logSuccess(userId, PROMPT, query, false, PromptSearchBasis.TAILORED,
                List.of(outfit.getId()));
    }

    @Test
    void search_matchingAProfileWithoutSex_infersGendersButKeepsTheProfileBudget() {
        when(userProfileQueryService.getById(userId)).thenReturn(profile(null, new BigDecimal("200")));
        PromptInferredQuery query = new PromptInferredQuery(englishBlueprints(), Set.of("Women"), null, false, List.of());
        when(promptExtractionService.tryExtractWithInferredFilters(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        service.search(userId, PROMPT, true);

        verify(promptOutfitGenerationService).buildOutfits(englishBlueprints(), Set.of("Women"),
                new BigDecimal("220.00"), List.of());
    }

    @Test
    void search_tailoredFindsNothing_fallsBackToTheRawTextWithTheProfileAudience() {
        PromptInferredQuery query = new PromptInferredQuery(englishBlueprints(), Set.of("Men"), null, false, List.of());
        when(promptExtractionService.tryExtractWithInferredFilters(PROMPT)).thenReturn(Optional.of(query));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any()))
                .thenReturn(Optional.empty(), Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, false);

        assertThat(result.fallback()).isTrue();
        ArgumentCaptor<List<OutfitBlueprint>> blueprints = ArgumentCaptor.forClass(List.class);
        verify(promptOutfitGenerationService, times(2)).buildOutfits(blueprints.capture(), any(), any(), any());
        assertThat(blueprints.getAllValues().get(1)).isEqualTo(textBlueprints(PROMPT));
        verify(promptOutfitGenerationService).buildOutfits(textBlueprints(PROMPT), Set.of("Women", "Unisex"),
                new BigDecimal("220.00"), List.of());
        verify(aiPromptQueryService).logSuccess(eq(userId), eq(PROMPT), any(), eq(false),
                eq(PromptSearchBasis.RAW_TEXT), eq(List.of(outfit.getId())));
        verify(promptExtractionService, never()).tryExtractGeneric(any(), any());
    }

    @Test
    void search_extractionUnusable_fallsBackToTheRawText() {
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.empty());
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(promptOutfitGenerationService).buildOutfits(eq(textBlueprints(PROMPT)), any(), any(), any());
        verify(aiPromptQueryService).logSuccess(eq(userId), eq(PROMPT), any(), eq(true),
                eq(PromptSearchBasis.RAW_TEXT), any());
    }

    @Test
    void search_rawTextFindsNothing_fallsBackToAGenericRequestForTheProfileAudience() {
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.empty());
        StructuredPromptQuery generic = StructuredPromptQuery.unrelaxed(englishBlueprints(), true);
        when(promptExtractionService.tryExtractGeneric(Set.of("Women", "Unisex"), new BigDecimal("200")))
                .thenReturn(Optional.of(generic));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any()))
                .thenReturn(Optional.empty(), Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(promptOutfitGenerationService).buildOutfits(englishBlueprints(), Set.of("Women", "Unisex"),
                new BigDecimal("220.00"), List.of());
        verify(aiPromptQueryService).logSuccess(userId, PROMPT, generic, true, PromptSearchBasis.GENERIC,
                List.of(outfit.getId()));
    }

    @Test
    void search_profileWithoutSexOrBudget_fallbackAudienceIsEveryGenderWithNoCeiling() {
        when(userProfileQueryService.getById(userId)).thenReturn(profile(null, null));
        when(promptExtractionService.tryExtractWithInferredFilters(PROMPT)).thenReturn(Optional.empty());
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        service.search(userId, PROMPT, false);

        verify(promptOutfitGenerationService).buildOutfits(textBlueprints(PROMPT),
                OutfitGenderFilterResolver.ALL_GENDERS, UNLIMITED, List.of());
    }

    @Test
    void search_nothingFoundAnywhere_logsOneFailureAndThrowsA502() {
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.empty());
        when(promptExtractionService.tryExtractGeneric(any(), any())).thenReturn(Optional.empty());
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.search(userId, PROMPT, true))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessageContaining("No viable product combination");
        verify(aiPromptQueryService, times(1)).logFailure(eq(userId), eq(PROMPT), any());
        verify(aiPromptQueryService, never()).logSuccess(any(), any(), any(), anyBoolean(), any(), any());
    }

    @Test
    void search_unexpectedFailure_isLoggedOnceAndMappedToA502WithTheSameMessage() {
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(
                StructuredPromptQuery.unrelaxed(englishBlueprints(), false)));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any()))
                .thenThrow(new IllegalStateException("embedding model not found"));

        assertThatThrownBy(() -> service.search(userId, PROMPT, true))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessage("embedding model not found");
        verify(aiPromptQueryService, times(1)).logFailure(userId, PROMPT, "embedding model not found");
    }

    @Test
    void search_unsafePrompt_neverReachesAModelAndAnswersWithAGenericRequest() {
        when(contentSafetyService.checkUserMessage(UNSAFE_PROMPT)).thenReturn(SafetyVerdict.unsafe(List.of("S1", "S10")));
        StructuredPromptQuery generic = StructuredPromptQuery.unrelaxed(englishBlueprints(), true);
        when(promptExtractionService.tryExtractGeneric(Set.of("Women", "Unisex"), new BigDecimal("200")))
                .thenReturn(Optional.of(generic));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, UNSAFE_PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(securityEventLogger).promptSearchFlagged(userId, "unsafe", List.of("S1", "S10"));
        verify(promptExtractionService).tryExtractGeneric(Set.of("Women", "Unisex"), new BigDecimal("200"));
        verifyNoMoreInteractions(promptExtractionService);
        assertNoBlueprintMentions(UNSAFE_PROMPT);
        verify(aiPromptQueryService).logSuccess(userId, UNSAFE_PROMPT, generic, true, PromptSearchBasis.GENERIC,
                List.of(outfit.getId()));
    }

    @Test
    void search_unsafePromptAndGenericRequestFindsNothing_searchesTheGenericPhrase() {
        when(contentSafetyService.checkUserMessage(UNSAFE_PROMPT)).thenReturn(SafetyVerdict.unsafe(List.of("S1")));
        when(promptExtractionService.tryExtractGeneric(any(), any())).thenReturn(Optional.empty());
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, UNSAFE_PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(promptOutfitGenerationService).buildOutfits(textBlueprints(GENERIC_PHRASE), Set.of("Women", "Unisex"),
                new BigDecimal("220.00"), List.of());
        assertNoBlueprintMentions(UNSAFE_PROMPT);
        verify(promptExtractionService).tryExtractGeneric(any(), any());
        verifyNoMoreInteractions(promptExtractionService);
        verify(aiPromptQueryService).logSuccess(eq(userId), eq(UNSAFE_PROMPT), any(), eq(true),
                eq(PromptSearchBasis.GENERIC_PHRASE), eq(List.of(outfit.getId())));
    }

    @Test
    void search_safetyCheckUnavailable_treatsThePromptAsFlagged() {
        when(contentSafetyService.checkUserMessage(PROMPT))
                .thenThrow(new ServiceUnavailableException("The content safety check is unavailable - try again later"));
        when(promptExtractionService.tryExtractGeneric(any(), any())).thenReturn(Optional.empty());
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isTrue();
        verify(securityEventLogger).promptSearchFlagged(userId, "check_unavailable", List.of());
        verify(promptExtractionService).tryExtractGeneric(any(), any());
        verifyNoMoreInteractions(promptExtractionService);
        assertNoBlueprintMentions(PROMPT);
    }

    @Test
    void search_nonEnglishSlotDescriptions_areExtractedOnceMore() {
        StructuredPromptQuery german = StructuredPromptQuery.unrelaxed(germanBlueprints(), false);
        StructuredPromptQuery english = StructuredPromptQuery.unrelaxed(englishBlueprints(), false);
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(german), Optional.of(english));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        service.search(userId, PROMPT, true);

        verify(promptExtractionService, times(2)).tryExtract(PROMPT);
        verify(promptOutfitGenerationService).buildOutfits(eq(englishBlueprints()), any(), any(), any());
    }

    @Test
    void search_slotDescriptionsStillNotEnglishAfterTheRetry_areUsedAsTheyAre() {
        StructuredPromptQuery german = StructuredPromptQuery.unrelaxed(germanBlueprints(), false);
        when(promptExtractionService.tryExtract(PROMPT)).thenReturn(Optional.of(german));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        PromptSearchResponse result = service.search(userId, PROMPT, true);

        assertThat(result.fallback()).isFalse();
        verify(promptExtractionService, times(2)).tryExtract(PROMPT);
        verify(promptOutfitGenerationService).buildOutfits(eq(germanBlueprints()), any(), any(), any());
    }

    @Test
    void search_englishSlotDescriptions_areNotExtractedTwice() {
        when(promptExtractionService.tryExtract(PROMPT))
                .thenReturn(Optional.of(StructuredPromptQuery.unrelaxed(englishBlueprints(), false)));
        when(promptOutfitGenerationService.buildOutfits(any(), any(), any(), any())).thenReturn(Optional.of(List.of(outfit)));

        service.search(userId, PROMPT, true);

        verify(promptExtractionService, times(1)).tryExtract(PROMPT);
    }

    private void assertNoBlueprintMentions(String text) {
        ArgumentCaptor<List<OutfitBlueprint>> blueprints = ArgumentCaptor.forClass(List.class);
        verify(promptOutfitGenerationService, atLeastOnce()).buildOutfits(blueprints.capture(),
                any(), any(), any());
        assertThat(blueprints.getAllValues()).flatMap(list -> list).flatMap(OutfitBlueprint::slots)
                .extracting(SlotDescription::description)
                .noneMatch(description -> description.contains(text));
    }

    private List<OutfitBlueprint> englishBlueprints() {
        return List.of(new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.TOP, "a light blue linen shirt with short sleeves"),
                new SlotDescription(GarmentRole.BOTTOM, "beige chino trousers with a straight leg"),
                new SlotDescription(GarmentRole.FOOTWEAR, "white leather sneakers for the summer"))));
    }

    private List<OutfitBlueprint> germanBlueprints() {
        return List.of(new OutfitBlueprint(List.of(
                new SlotDescription(GarmentRole.TOP, "eine weiße Bluse aus Leinen mit kurzen Ärmeln"),
                new SlotDescription(GarmentRole.BOTTOM, "eine hellblaue Jeans mit geradem Bein"),
                new SlotDescription(GarmentRole.FOOTWEAR, "weiße Turnschuhe aus Leder für den Sommer"))));
    }

    private List<OutfitBlueprint> textBlueprints(String text) {
        return List.of(
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.TOP, text),
                        new SlotDescription(GarmentRole.BOTTOM, text),
                        new SlotDescription(GarmentRole.FOOTWEAR, text))),
                new OutfitBlueprint(List.of(
                        new SlotDescription(GarmentRole.FULL_BODY, text),
                        new SlotDescription(GarmentRole.FOOTWEAR, text))));
    }

    private UserProfile profile(Sex sex, BigDecimal budget) {
        return UserProfile.builder().userId(userId).sex(sex).averageBudgetPerOutfit(budget).build();
    }
}
