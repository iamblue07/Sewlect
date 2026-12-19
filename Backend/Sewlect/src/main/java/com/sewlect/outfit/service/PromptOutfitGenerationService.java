package com.sewlect.outfit.service;

import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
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
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.AiPromptQueryStatus;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.outfit.enums.RelaxableRule;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.domain.Vector;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitPromptProperties.class)
public class PromptOutfitGenerationService {

    private static final String GENERIC_ANSWER =
            "Prompt extraction found no usable clothing request and proposed generic outfits instead";

    private final PromptExtractionService promptExtractionService;
    private final PromptQueryEmbeddingService promptQueryEmbeddingService;
    private final OutfitAssemblyEngine outfitAssemblyEngine;
    private final OutfitGenderFilterResolver outfitGenderFilterResolver;
    private final OutfitBatchPersistenceService outfitBatchPersistenceService;
    private final UserProfileQueryService userProfileQueryService;
    private final AiPromptQueryService aiPromptQueryService;
    private final BudgetCeilingResolver budgetCeilingResolver;
    private final OutfitPromptProperties properties;

    public PromptQueryOutcome execute(UUID userId, String rawPrompt, boolean matchProfile) {
        try {
            return matchProfile
                    ? executeAgainstProfile(userId, rawPrompt)
                    : executeWithInferredFilters(userId, rawPrompt);
        } catch (RuntimeException e) {
            AiPromptQuery failure = logFailurePreservingCause(userId, rawPrompt, e);
            return new PromptQueryOutcome(failure.getId(), AiPromptQueryStatus.FAILED, e.getMessage(), List.of());
        }
    }

    public Optional<List<Outfit>> buildOutfits(List<OutfitBlueprint> blueprints, Set<String> genders,
                                               BigDecimal priceCeiling, Collection<RelaxableRule> relaxedRules) {
        Map<String, float[]> embeddings = embedDescriptions(blueprints);
        List<List<PlannedSlot>> plans = blueprints.stream()
                .map(blueprint -> blueprint.slots().stream()
                        .map(slot -> new PlannedSlot(slot.role(), embeddings.get(slot.description())))
                        .toList())
                .toList();
        AssemblyResult result = outfitAssemblyEngine.assemble(AssemblyRequest.forSearch(genders, priceCeiling,
                properties.batchSize(), plans, Set.copyOf(relaxedRules)));
        AssemblyStats stats = result.stats();
        log.debug("Prompt outfit generation built {}/{} outfits from {} blueprint(s) in {} attempts; {} failed the "
                        + "rules, {} failed the difference check, {} slot queries came back empty",
                result.outfits().size(), properties.batchSize(), blueprints.size(), stats.attempts(),
                stats.ruleFailures(), stats.differenceFailures(), stats.emptySlotQueries());
        if (result.outfits().isEmpty()) {
            return Optional.empty();
        }
        List<PersistenceCandidate> bestFirst = result.outfits().stream()
                .sorted(Comparator.comparing((PersistenceCandidate candidate) -> candidate.breakdown().finalScore())
                        .reversed())
                .toList();
        return Optional.of(outfitBatchPersistenceService.persistWithSingleRetry(bestFirst));
    }

    private AiPromptQuery logFailurePreservingCause(UUID userId, String rawPrompt, RuntimeException cause) {
        try {
            return aiPromptQueryService.logFailure(userId, rawPrompt, cause.getMessage());
        } catch (RuntimeException loggingFailure) {
            loggingFailure.addSuppressed(cause);
            throw loggingFailure;
        }
    }

    private PromptQueryOutcome executeAgainstProfile(UUID userId, String rawPrompt) {
        UserProfile profile = userProfileQueryService.getById(userId);
        BigDecimal priceCeiling = budgetCeilingResolver.resolve(profile.getAverageBudgetPerOutfit());

        if (profile.getSex() == null) {
            PromptInferredQuery query = promptExtractionService.extractWithInferredFilters(rawPrompt);
            return buildOutcome(new Extraction(userId, rawPrompt, query, true, query.generic()), query.blueprints(),
                    query.genders(), priceCeiling, query.relaxedRules());
        }

        StructuredPromptQuery query = promptExtractionService.extract(rawPrompt);
        Set<String> genders = outfitGenderFilterResolver.allowedGenders(profile.getSex());
        return buildOutcome(new Extraction(userId, rawPrompt, query, true, query.generic()), query.blueprints(),
                genders, priceCeiling, query.relaxedRules());
    }

    private PromptQueryOutcome executeWithInferredFilters(UUID userId, String rawPrompt) {
        PromptInferredQuery query = promptExtractionService.extractWithInferredFilters(rawPrompt);
        BigDecimal priceCeiling = budgetCeilingResolver.resolve(query.budget());
        return buildOutcome(new Extraction(userId, rawPrompt, query, false, query.generic()), query.blueprints(),
                query.genders(), priceCeiling, query.relaxedRules());
    }

    private PromptQueryOutcome buildOutcome(Extraction extraction, List<OutfitBlueprint> blueprints,
                                            Set<String> genders, BigDecimal priceCeiling,
                                            List<RelaxableRule> relaxedRules) {
        if (extraction.generic()) {
            throw new ExternalServiceException(GENERIC_ANSWER);
        }
        List<Outfit> outfits = buildOutfits(blueprints, genders, priceCeiling, relaxedRules)
                .orElseThrow(() -> new ExternalServiceException(
                        "No viable product combination was found for any extracted blueprint"));

        List<UUID> outfitIds = outfits.stream().map(Outfit::getId).toList();
        AiPromptQuery success = aiPromptQueryService.logSuccess(extraction.userId(), extraction.rawPrompt(),
                extraction.loggedQuery(), extraction.matchProfile(), PromptSearchBasis.TAILORED, outfitIds);

        return new PromptQueryOutcome(success.getId(), AiPromptQueryStatus.SUCCESS, null, outfits);
    }

    private Map<String, float[]> embedDescriptions(List<OutfitBlueprint> blueprints) {
        List<String> descriptions = blueprints.stream()
                .flatMap(blueprint -> blueprint.slots().stream())
                .map(SlotDescription::description)
                .distinct()
                .toList();
        List<Vector> embeddings = promptQueryEmbeddingService.embedAll(descriptions);
        Map<String, float[]> embeddingsByDescription = new HashMap<>();
        for (int i = 0; i < descriptions.size(); i++) {
            embeddingsByDescription.put(descriptions.get(i), embeddings.get(i).toFloatArray());
        }
        return embeddingsByDescription;
    }

    private record Extraction(UUID userId, String rawPrompt, Object loggedQuery, boolean matchProfile,
                              boolean generic) {
    }
}
