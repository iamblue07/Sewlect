package com.sewlect.outfit.service;

import com.sewlect.common.ai.domain.SafetyVerdict;
import com.sewlect.common.ai.service.ContentSafetyService;
import com.sewlect.common.ai.service.LanguageDetectionService;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.exception.ServiceUnavailableException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.outfit.domain.OutfitBlueprint;
import com.sewlect.outfit.domain.PromptInferredQuery;
import com.sewlect.outfit.domain.PromptSearchResult;
import com.sewlect.outfit.domain.SlotDescription;
import com.sewlect.outfit.domain.StructuredPromptQuery;
import com.sewlect.outfit.dto.PromptSearchResponse;
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.enums.RelaxableRule;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import com.sewlect.outfit.support.OutfitResponseAssembler;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.stream.Collectors;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitPromptProperties.class)
public class PromptSearchService {

    private static final String FLAG_UNSAFE = "unsafe";
    private static final String FLAG_CHECK_UNAVAILABLE = "check_unavailable";
    private static final String SLOT_SEPARATOR = ". ";
    private static final String NO_OUTFITS =
            "No viable product combination was found for the prompt or for any fallback search";
    private static final List<List<GarmentRole>> TEXT_SEARCH_SHAPES = List.of(
            List.of(GarmentRole.TOP, GarmentRole.BOTTOM, GarmentRole.FOOTWEAR),
            List.of(GarmentRole.FULL_BODY, GarmentRole.FOOTWEAR));

    private final ContentSafetyService contentSafetyService;
    private final SecurityEventLogger securityEventLogger;
    private final PromptExtractionService promptExtractionService;
    private final PromptOutfitGenerationService promptOutfitGenerationService;
    private final LanguageDetectionService languageDetectionService;
    private final UserProfileQueryService userProfileQueryService;
    private final OutfitGenderFilterResolver outfitGenderFilterResolver;
    private final BudgetCeilingResolver budgetCeilingResolver;
    private final AiPromptQueryService aiPromptQueryService;
    private final OutfitResponseAssembler outfitResponseAssembler;
    private final OutfitPromptProperties properties;

    public PromptSearchResponse search(UUID userId, String rawPrompt, boolean matchProfile) {
        Optional<PromptSearchResult> result;
        try {
            result = run(userId, rawPrompt, matchProfile);
        } catch (RuntimeException e) {
            logFailurePreservingCause(userId, rawPrompt, e);
            throw new ExternalServiceException(e.getMessage());
        }
        if (result.isEmpty()) {
            aiPromptQueryService.logFailure(userId, rawPrompt, NO_OUTFITS);
            throw new ExternalServiceException(NO_OUTFITS);
        }
        PromptSearchResult found = result.get();
        return new PromptSearchResponse(outfitResponseAssembler.toResponses(found.outfits(), userId),
                found.basis() != PromptSearchBasis.TAILORED, found.relaxedRules());
    }

    private Optional<PromptSearchResult> run(UUID userId, String rawPrompt, boolean matchProfile) {
        UserProfile profile = userProfileQueryService.getById(userId);
        Audience profileAudience = new Audience(
                outfitGenderFilterResolver.allowedGenders(profile.getSex()), profile.getAverageBudgetPerOutfit());
        SearchRequest request = new SearchRequest(userId, rawPrompt, matchProfile);

        if (isFlagged(userId, rawPrompt)) {
            return searchGeneric(request, profileAudience)
                    .or(() -> searchText(request, properties.genericPhrase(), PromptSearchBasis.GENERIC_PHRASE,
                            profileAudience));
        }
        return searchTailored(request, profile)
                .or(() -> searchText(request, rawPrompt, PromptSearchBasis.RAW_TEXT, profileAudience))
                .or(() -> searchGeneric(request, profileAudience));
    }

    private boolean isFlagged(UUID userId, String rawPrompt) {
        try {
            SafetyVerdict verdict = contentSafetyService.checkUserMessage(rawPrompt);
            if (verdict.safe()) {
                return false;
            }
            securityEventLogger.promptSearchFlagged(userId, FLAG_UNSAFE, verdict.categories());
            return true;
        } catch (ServiceUnavailableException e) {
            securityEventLogger.promptSearchFlagged(userId, FLAG_CHECK_UNAVAILABLE, List.of());
            return true;
        }
    }

    private Optional<PromptSearchResult> searchTailored(SearchRequest request, UserProfile profile) {
        if (request.matchProfile() && profile.getSex() != null) {
            return withEnglishSlots(() -> promptExtractionService.tryExtract(request.rawPrompt()),
                    StructuredPromptQuery::blueprints)
                    .flatMap(query -> build(request, query.blueprints(),
                            outfitGenderFilterResolver.allowedGenders(profile.getSex()),
                            budgetCeilingResolver.resolve(profile.getAverageBudgetPerOutfit()), query,
                            basisOf(query.generic()), query.relaxedRules()));
        }
        return withEnglishSlots(() -> promptExtractionService.tryExtractWithInferredFilters(request.rawPrompt()),
                PromptInferredQuery::blueprints)
                .flatMap(query -> build(request, query.blueprints(), query.genders(),
                        budgetCeilingResolver.resolve(request.matchProfile()
                                ? profile.getAverageBudgetPerOutfit()
                                : query.budget()),
                        query, basisOf(query.generic()), query.relaxedRules()));
    }

    private Optional<PromptSearchResult> searchText(SearchRequest request, String text, PromptSearchBasis basis,
                                                    Audience audience) {
        List<OutfitBlueprint> blueprints = TEXT_SEARCH_SHAPES.stream()
                .map(roles -> new OutfitBlueprint(roles.stream()
                        .map(role -> new SlotDescription(role, text))
                        .toList()))
                .toList();
        StructuredPromptQuery loggedQuery = StructuredPromptQuery.unrelaxed(blueprints,
                basis == PromptSearchBasis.GENERIC_PHRASE);
        return build(request, blueprints, audience.genders(), budgetCeilingResolver.resolve(audience.budget()),
                loggedQuery, basis, List.of());
    }

    private Optional<PromptSearchResult> searchGeneric(SearchRequest request, Audience audience) {
        return promptExtractionService.tryExtractGeneric(audience.genders(), audience.budget())
                .flatMap(query -> build(request, query.blueprints(), audience.genders(),
                        budgetCeilingResolver.resolve(audience.budget()), query, PromptSearchBasis.GENERIC,
                        List.of()));
    }

    private Optional<PromptSearchResult> build(SearchRequest request, List<OutfitBlueprint> blueprints,
                                               Set<String> genders, BigDecimal priceCeiling, Object loggedQuery,
                                               PromptSearchBasis basis, List<RelaxableRule> requestedRelaxation) {
        List<RelaxableRule> relaxedRules = basis == PromptSearchBasis.TAILORED ? requestedRelaxation : List.of();
        return promptOutfitGenerationService.buildOutfits(blueprints, genders, priceCeiling, relaxedRules)
                .map(outfits -> {
                    List<UUID> outfitIds = outfits.stream().map(Outfit::getId).toList();
                    AiPromptQuery row = aiPromptQueryService.logSuccess(request.userId(), request.rawPrompt(),
                            loggedQuery, request.matchProfile(), basis, outfitIds);
                    log.info("Prompt search for user {} answered from basis {} with {} outfits, relaxed rules {}",
                            request.userId(), basis, outfits.size(), relaxedRules);
                    return new PromptSearchResult(row.getId(), basis, outfits, relaxedRules);
                });
    }

    private <T> Optional<T> withEnglishSlots(Supplier<Optional<T>> extraction,
                                             Function<T, List<OutfitBlueprint>> blueprints) {
        Optional<T> first = extraction.get();
        if (first.isEmpty() || isEnglish(blueprints.apply(first.get()))) {
            return first;
        }
        log.warn("Prompt extraction wrote slot descriptions in a language other than English; retrying once");
        Optional<T> second = extraction.get();
        if (second.isEmpty()) {
            log.warn("Prompt extraction retry gave no usable answer; using the non-English slot descriptions as they are");
            return first;
        }
        if (!isEnglish(blueprints.apply(second.get()))) {
            log.warn("Prompt extraction retry still wrote non-English slot descriptions; using them as they are");
        }
        return second;
    }

    private boolean isEnglish(List<OutfitBlueprint> blueprints) {
        String descriptions = blueprints.stream()
                .flatMap(blueprint -> blueprint.slots().stream())
                .map(SlotDescription::description)
                .distinct()
                .collect(Collectors.joining(SLOT_SEPARATOR));
        return !languageDetectionService.isConfidentlyNot(descriptions, Locale.ENGLISH);
    }

    private PromptSearchBasis basisOf(boolean generic) {
        return generic ? PromptSearchBasis.GENERIC : PromptSearchBasis.TAILORED;
    }

    private void logFailurePreservingCause(UUID userId, String rawPrompt, RuntimeException cause) {
        try {
            aiPromptQueryService.logFailure(userId, rawPrompt, cause.getMessage());
        } catch (RuntimeException loggingFailure) {
            loggingFailure.addSuppressed(cause);
            throw loggingFailure;
        }
    }

    private record SearchRequest(UUID userId, String rawPrompt, boolean matchProfile) {
    }

    private record Audience(Set<String> genders, @Nullable BigDecimal budget) {
    }
}
