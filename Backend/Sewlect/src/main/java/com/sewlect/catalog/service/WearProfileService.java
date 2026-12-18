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
import java.util.Map;

@Service
@AllArgsConstructor
public class WearProfileService {

    private final WearProfileResolver resolver;
    private final WearProfileQuestions questions;
    private final DecisionModelClient decisionModelClient;

    public WearProfileOutcome profile(WearProfileSubject subject, String model) {
        WearResolution resolution = resolver.resolve(subject);
        if (resolution.open().isEmpty()) {
            return new WearProfileOutcome(resolution.settled(), false, 0, 0);
        }
        DecisionResult result = decisionModelClient.decide(model, questions.build(subject, resolution.open()));
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.putAll(resolution.settled());
        for (WearAttribute attribute : resolution.open()) {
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

    private ExternalServiceException unusable(WearAttribute attribute, @Nullable String choice) {
        return new ExternalServiceException(choice == null
                ? "The judge gave no answer for " + attribute.key()
                : "The judge answered " + choice + " for " + attribute.key() + ", which is not an option");
    }
}
