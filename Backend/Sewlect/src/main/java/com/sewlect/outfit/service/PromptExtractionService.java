package com.sewlect.outfit.service;

import com.sewlect.common.ai.config.DeepInfraConfig;
import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.domain.OutfitBlueprint;
import com.sewlect.outfit.domain.PromptInferredQuery;
import com.sewlect.outfit.domain.SlotDescription;
import com.sewlect.outfit.domain.StructuredPromptQuery;
import com.sewlect.outfit.enums.OutfitShapeViolation;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.support.OutfitGenderFilterResolver;
import com.sewlect.outfit.support.OutfitShapeValidator;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.jspecify.annotations.Nullable;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Pattern;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitPromptProperties.class)
public class PromptExtractionService {

    private static final String OPERATION_EXTRACT = "extract-blueprints";
    private static final String OPERATION_EXTRACT_INFERRED = "extract-blueprints-inferred-filters";
    private static final String OPERATION_EXTRACT_GENERIC = "extract-generic-blueprints";
    private static final String OPERATION_EXTRACT_SINGLE_SLOT = "extract-single-slot";

    private static final String BLUEPRINTS_LABEL = "prompt extraction";
    private static final String SINGLE_SLOT_LABEL = "single-slot prompt extraction";
    private static final String NO_BLUEPRINTS = "returned no usable blueprints";
    private static final String NO_DESCRIPTION = "returned no usable description";

    private static final Pattern REQUEST_TAG = Pattern.compile("<\\s*/?\\s*request\\s*>", Pattern.CASE_INSENSITIVE);

    private final OpenAiChatModel chatModel;
    private final OutfitPromptProperties properties;
    private final ExternalCallLogger externalCallLogger;
    private final OutfitShapeValidator outfitShapeValidator;
    private final AiModelSelection aiModelSelection;
    private final PromptTemplates promptTemplates;

    public StructuredPromptQuery extract(String rawPrompt) {
        StructuredPromptQuery query = call(OPERATION_EXTRACT, buildPrompt(rawPrompt), StructuredPromptQuery.class,
                BLUEPRINTS_LABEL, NO_BLUEPRINTS);
        requireBlueprints(query.blueprints());
        query.blueprints().forEach(this::validateShape);
        return query;
    }

    public PromptInferredQuery extractWithInferredFilters(String rawPrompt) {
        PromptInferredQuery query = call(OPERATION_EXTRACT_INFERRED, buildInferredFiltersPrompt(rawPrompt),
                PromptInferredQuery.class, BLUEPRINTS_LABEL, NO_BLUEPRINTS);
        requireBlueprints(query.blueprints());
        query.blueprints().forEach(this::validateShape);
        validateGenders(query.genders());
        return query;
    }

    public Optional<StructuredPromptQuery> tryExtract(String rawPrompt) {
        return tryCall(OPERATION_EXTRACT, buildPrompt(rawPrompt), StructuredPromptQuery.class)
                .flatMap(query -> validBlueprints(query.blueprints())
                        .map(valid -> new StructuredPromptQuery(valid, query.generic(), query.relaxedRules())));
    }

    public Optional<PromptInferredQuery> tryExtractWithInferredFilters(String rawPrompt) {
        return tryCall(OPERATION_EXTRACT_INFERRED, buildInferredFiltersPrompt(rawPrompt), PromptInferredQuery.class)
                .flatMap(query -> validBlueprints(query.blueprints())
                        .map(valid -> new PromptInferredQuery(valid, validGendersOrAll(query.genders()),
                                query.budget(), query.generic(), query.relaxedRules())));
    }

    public Optional<StructuredPromptQuery> tryExtractGeneric(Set<String> genders, @Nullable BigDecimal budget) {
        return tryCall(OPERATION_EXTRACT_GENERIC, buildGenericPrompt(genders, budget), StructuredPromptQuery.class)
                .flatMap(query -> validBlueprints(query.blueprints()))
                .map(valid -> StructuredPromptQuery.unrelaxed(valid, true));
    }

    public String extractSingleSlot(String rawPrompt, GarmentRole role) {
        SlotDescription result = call(OPERATION_EXTRACT_SINGLE_SLOT, buildSingleSlotPrompt(rawPrompt, role),
                SlotDescription.class, SINGLE_SLOT_LABEL, NO_DESCRIPTION);
        if (!StringUtils.hasText(result.description())) {
            throw new ExternalServiceException("DeepInfra " + SINGLE_SLOT_LABEL + " " + NO_DESCRIPTION);
        }
        return result.description();
    }

    private <T> T call(String operation, String prompt, Class<T> type, String label, String emptyResult) {
        long startedAt = System.nanoTime();
        T result;
        try {
            result = ChatClient.create(chatModel).prompt()
                    .options(OpenAiChatOptions.builder().model(aiModelSelection.chatModel()))
                    .user(prompt)
                    .call()
                    .entity(type);
        } catch (RuntimeException e) {
            logCall(operation, startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ExternalServiceException("DeepInfra " + label + " failed: " + e.getMessage());
        }
        if (result == null) {
            logCall(operation, startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ExternalServiceException("DeepInfra " + label + " " + emptyResult);
        }
        logCall(operation, startedAt, ExternalCallOutcome.SUCCESS);
        return result;
    }

    private <T> Optional<T> tryCall(String operation, String prompt, Class<T> type) {
        try {
            return Optional.of(call(operation, prompt, type, BLUEPRINTS_LABEL, NO_BLUEPRINTS));
        } catch (ExternalServiceException e) {
            log.warn("Prompt extraction {} gave no usable answer: {}", operation, e.getMessage());
            return Optional.empty();
        }
    }

    private Optional<List<OutfitBlueprint>> validBlueprints(@Nullable List<OutfitBlueprint> blueprints) {
        if (blueprints == null) {
            return Optional.empty();
        }
        List<OutfitBlueprint> valid = blueprints.stream()
                .filter(Objects::nonNull)
                .filter(this::isValidBlueprint)
                .toList();
        if (valid.size() < blueprints.size()) {
            log.warn("Prompt extraction dropped {} of {} blueprints that broke the shape rules",
                    blueprints.size() - valid.size(), blueprints.size());
        }
        return valid.isEmpty() ? Optional.empty() : Optional.of(valid);
    }

    private boolean isValidBlueprint(OutfitBlueprint blueprint) {
        if (blueprint.slots() == null || blueprint.slots().isEmpty()) {
            return false;
        }
        boolean slotsComplete = blueprint.slots().stream().allMatch(slot ->
                slot != null && slot.role() != null && StringUtils.hasText(slot.description()));
        if (!slotsComplete) {
            return false;
        }
        List<GarmentRole> roles = blueprint.slots().stream().map(SlotDescription::role).toList();
        return outfitShapeValidator.findViolation(roles).isEmpty();
    }

    private Set<String> validGendersOrAll(@Nullable Set<String> genders) {
        if (genders == null || genders.isEmpty() || !OutfitGenderFilterResolver.ALL_GENDERS.containsAll(genders)) {
            return OutfitGenderFilterResolver.ALL_GENDERS;
        }
        return genders;
    }

    private void requireBlueprints(@Nullable List<OutfitBlueprint> blueprints) {
        if (blueprints == null || blueprints.isEmpty()) {
            throw new ExternalServiceException("DeepInfra " + BLUEPRINTS_LABEL + " " + NO_BLUEPRINTS);
        }
    }

    private void validateShape(OutfitBlueprint blueprint) {
        List<GarmentRole> roles = blueprint.slots().stream().map(SlotDescription::role).toList();
        outfitShapeValidator.findViolation(roles).ifPresent(violation -> {
            throw new ExternalServiceException(shapeViolationMessage(violation, roles));
        });
    }

    private String shapeViolationMessage(OutfitShapeViolation violation, List<GarmentRole> roles) {
        return switch (violation) {
            case DUPLICATE_ROLE -> "Structured prompt extraction returned a blueprint with duplicate slot roles: " + roles;
            case INVALID_CORE ->
                    "Structured prompt extraction returned a blueprint violating the top+bottom/full_body shape rule: " + roles;
            case MISSING_FOOTWEAR -> "Structured prompt extraction returned a blueprint missing footwear: " + roles;
        };
    }

    private void validateGenders(@Nullable Set<String> genders) {
        if (genders == null || genders.isEmpty()) {
            throw new ExternalServiceException("DeepInfra prompt extraction returned no inferred genders");
        }
        if (!OutfitGenderFilterResolver.ALL_GENDERS.containsAll(genders)) {
            throw new ExternalServiceException(
                    "DeepInfra prompt extraction returned an invalid gender category: " + genders);
        }
    }

    private void logCall(String operation, long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(DeepInfraConfig.PROVIDER, operation,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }

    private String asRequestData(String rawPrompt) {
        String data = rawPrompt;
        String stripped = REQUEST_TAG.matcher(data).replaceAll("");
        while (!stripped.equals(data)) {
            data = stripped;
            stripped = REQUEST_TAG.matcher(data).replaceAll("");
        }
        return data;
    }

    private String buildPrompt(String rawPrompt) {
        return promptTemplates.render(PromptName.OUTFIT_BLUEPRINTS,
                blueprintVariables(rawPrompt));
    }

    private String buildInferredFiltersPrompt(String rawPrompt) {
        return promptTemplates.render(PromptName.OUTFIT_BLUEPRINTS_INFERRED_FILTERS,
                blueprintVariables(rawPrompt));
    }

    private String buildGenericPrompt(Set<String> genders, @Nullable BigDecimal budget) {
        String audience = String.join(", ", new TreeSet<>(genders));
        String budgetLine = budget == null
                ? promptTemplates.renderSection(PromptName.OUTFIT_BUDGET_LINE, "none")
                : promptTemplates.renderSection(PromptName.OUTFIT_BUDGET_LINE, "limited",
                        Map.of("budget", budget.toPlainString()));
        return promptTemplates.render(PromptName.OUTFIT_GENERIC_BLUEPRINTS, Map.of(
                "maxBlueprints", properties.maxBlueprints(),
                "audience", audience,
                "budgetLine", budgetLine,
                "blueprintShape", promptTemplates.render(PromptName.OUTFIT_BLUEPRINT_SHAPE),
                "outfitRules", promptTemplates.render(PromptName.OUTFIT_RULES)));
    }

    private String buildSingleSlotPrompt(String rawPrompt, GarmentRole role) {
        return promptTemplates.render(PromptName.OUTFIT_SINGLE_SLOT,
                Map.of("request", asRequestData(rawPrompt), "role", role));
    }

    private Map<String, Object> blueprintVariables(String rawPrompt) {
        return Map.of(
                "request", asRequestData(rawPrompt),
                "requestRules", promptTemplates.render(PromptName.OUTFIT_REQUEST_RULES),
                "maxBlueprints", properties.maxBlueprints(),
                "blueprintShape", promptTemplates.render(PromptName.OUTFIT_BLUEPRINT_SHAPE),
                "outfitRules", promptTemplates.render(PromptName.OUTFIT_RULES),
                "relaxation", promptTemplates.render(PromptName.OUTFIT_RELAXATION));
    }
}
