package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.AuditedProduct;
import com.sewlect.catalog.domain.RankedOption;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.support.AuditOptionSelector;
import com.sewlect.catalog.support.AuditVerdictResolver;
import com.sewlect.catalog.support.CatalogAuditQuestions;
import com.sewlect.common.ai.domain.DecisionAnswer;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.ai.domain.DecisionUsage;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.service.DecisionModelClient;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Service
@AllArgsConstructor
public class CatalogAuditService {

    // Part of the stored audit format: the review screens show this many alternatives per check.
    public static final int TOP_OPTIONS = 5;
    private static final int MIN_CHOICE_OPTIONS = 2;

    private final DecisionModelClient decisionModelClient;
    private final CatalogAuditQuestions questions;
    private final AuditOptionSelector optionSelector;
    private final AuditVerdictResolver verdictResolver;
    private final DeepInfraProperties deepInfraProperties;

    public AuditOutcome audit(AuditedProduct product, AuditRunSettings settings) {
        DecisionModelLimits limits = deepInfraProperties.decisionLimits().of(settings.model());
        DecisionResult pass1 = decisionModelClient.decide(settings.model(), questions.pass1(product));
        Map<AuditCheck, Double> scores = readScores(product, pass1);

        List<AuditCheck> lowChecks = new ArrayList<>();
        Map<AuditAttribute, List<String>> options = new EnumMap<>(AuditAttribute.class);
        for (AuditCheck check : AuditCheck.values()) {
            AuditAttribute attribute = check.attribute();
            if (attribute != null && questions.pinned(product, attribute)) {
                continue;
            }
            boolean unknown = attribute != null && product.value(attribute) == null;
            if (!unknown && !verdictResolver.isLow(scores, check, settings)) {
                continue;
            }
            lowChecks.add(check);
            if (attribute != null) {
                List<String> choices = optionSelector.select(settings.vocabulary(attribute), product.value(attribute),
                        limits.maxChoiceOptions());
                if (choices.size() >= MIN_CHOICE_OPTIONS) {
                    options.put(attribute, choices);
                }
            }
        }

        List<AuditSuggestion> suggestions = List.of();
        DecisionUsage pass2Usage = DecisionUsage.NONE;
        if (!options.isEmpty()) {
            DecisionResult pass2 = decisionModelClient.decide(settings.model(), questions.pass2(product, options));
            suggestions = readSuggestions(product, options, pass2);
            pass2Usage = pass2.usageOrNone();
        }

        AuditVerdict verdict = verdictResolver.resolve(scores, lowChecks, suggestions, settings);
        DecisionUsage pass1Usage = pass1.usageOrNone();
        return new AuditOutcome(scores, suggestions, verdict, verdictResolver.score(scores),
                pass1Usage.inputTokens() + pass2Usage.inputTokens(),
                pass1Usage.outputTokens() + pass2Usage.outputTokens());
    }

    private Map<AuditCheck, Double> readScores(AuditedProduct product, DecisionResult result) {
        Map<AuditCheck, Double> scores = new EnumMap<>(AuditCheck.class);
        for (AuditCheck check : AuditCheck.values()) {
            if (!asked(product, check)) {
                continue;
            }
            double probability = result.noul(check.questionId())
                    .orElseThrow(() -> new IllegalStateException("The judge gave no score for " + check.questionId()));
            scores.put(check, probability);
        }
        return scores;
    }

    private boolean asked(AuditedProduct product, AuditCheck check) {
        if (check == AuditCheck.SINGLE_ITEM) {
            return true;
        }
        if (check == AuditCheck.NAME) {
            return product.name() != null;
        }
        AuditAttribute attribute = check.attribute();
        return product.value(attribute) != null && !questions.pinned(product, attribute);
    }

    private List<AuditSuggestion> readSuggestions(AuditedProduct product, Map<AuditAttribute, List<String>> options,
                                                  DecisionResult result) {
        List<AuditSuggestion> suggestions = new ArrayList<>();
        options.forEach((attribute, choices) -> {
            String questionId = AuditCheck.of(attribute).questionId();
            DecisionAnswer answer = result.answer(questionId)
                    .orElseThrow(() -> new IllegalStateException("The judge gave no choice for " + questionId));
            String choice = answer.choice();
            if (choice == null || !choices.contains(choice)) {
                throw new IllegalStateException("The judge chose an unknown option for " + questionId);
            }
            Map<String, Double> probabilities = answer.probabilities() != null
                    ? answer.probabilities()
                    : Map.of();
            String current = product.value(attribute);
            double confidence = answer.confidence() != null
                    ? answer.confidence()
                    : probabilities.getOrDefault(choice, 0.0);
            Double currentProbability = current != null ? probabilities.getOrDefault(current, 0.0) : null;
            suggestions.add(new AuditSuggestion(attribute, current, choice, confidence, currentProbability,
                    top(probabilities)));
        });
        return suggestions;
    }

    private List<RankedOption> top(Map<String, Double> probabilities) {
        return probabilities.entrySet().stream()
                .sorted(Map.Entry.<String, Double>comparingByValue(Comparator.reverseOrder())
                        .thenComparing(Map.Entry.comparingByKey()))
                .limit(TOP_OPTIONS)
                .map(entry -> new RankedOption(entry.getKey(), entry.getValue()))
                .toList();
    }
}
