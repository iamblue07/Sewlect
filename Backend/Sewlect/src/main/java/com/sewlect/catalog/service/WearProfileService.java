package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.WearProfileOutcome;
import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearResolution;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.support.WearProfileQuestions;
import com.sewlect.catalog.support.WearProfileResolver;
import com.sewlect.common.ai.domain.DecisionAnswer;
import com.sewlect.common.ai.domain.DecisionResult;
import com.sewlect.common.ai.domain.DecisionUsage;
import com.sewlect.common.ai.service.DecisionModelClient;
import com.sewlect.common.exception.ExternalServiceException;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Service
@AllArgsConstructor
public class WearProfileService {

    private final WearProfileResolver resolver;
    private final WearProfileQuestions questions;
    private final DecisionModelClient decisionModelClient;

    public WearProfileOutcome profile(WearProfileSubject subject, String model) {
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        WearResolution resolution = resolver.resolve(subject);
        values.putAll(resolution.settled());
        values.putAll(manualValues(subject));
        List<WearAttribute> open = resolution.open().stream()
                .filter(attribute -> !values.containsKey(attribute))
                .toList();
        if (open.isEmpty()) {
            return new WearProfileOutcome(Collections.unmodifiableMap(values), false, 0, 0);
        }
        DecisionResult result = decisionModelClient.decide(model, questions.build(subject, open));
        for (WearAttribute attribute : open) {
            DecisionAnswer answer = result.answer(attribute.questionId())
                    .orElseThrow(() -> unusable(attribute, null));
            Enum<?> choice = attribute.option(subject.garmentRole(), answer.choice())
                    .orElseThrow(() -> unusable(attribute, answer.choice()));
            values.put(attribute, WearValue.judge(choice, answer.confidence()));
        }
        DecisionUsage usage = result.usageOrNone();
        return new WearProfileOutcome(Collections.unmodifiableMap(values), true, usage.inputTokens(),
                usage.outputTokens());
    }

    public WearProfileOutcome reapplyRules(WearProfileSubject subject) {
        Map<WearAttribute, WearValue> ruled = resolver.resolve(subject).settled();
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        for (WearAttribute attribute : WearAttribute.values()) {
            if (!attribute.appliesTo(subject.garmentRole())) {
                continue;
            }
            WearValue current = subject.current().get(attribute);
            WearValue fromRules = ruled.get(attribute);
            WearValue kept = fromRules != null && (current == null || current.source().refreshedByRules())
                    ? fromRules
                    : current;
            if (kept != null) {
                values.put(attribute, kept);
            }
        }
        return new WearProfileOutcome(Collections.unmodifiableMap(values), false, 0, 0);
    }

    private static Map<WearAttribute, WearValue> manualValues(WearProfileSubject subject) {
        Map<WearAttribute, WearValue> manual = new EnumMap<>(WearAttribute.class);
        subject.current().forEach((attribute, value) -> {
            if (value.manual() && attribute.appliesTo(subject.garmentRole())) {
                manual.put(attribute, value);
            }
        });
        return manual;
    }

    private ExternalServiceException unusable(WearAttribute attribute, @Nullable String choice) {
        return new ExternalServiceException(choice == null
                ? "The judge gave no answer for " + attribute.key()
                : "The judge answered " + choice + " for " + attribute.key() + ", which is not an option");
    }
}
