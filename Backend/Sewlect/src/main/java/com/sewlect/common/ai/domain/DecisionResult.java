package com.sewlect.common.ai.domain;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import org.jspecify.annotations.Nullable;

import java.util.Map;
import java.util.Optional;

@JsonIgnoreProperties(ignoreUnknown = true)
public record DecisionResult(
        @Nullable String model,
        Map<String, DecisionAnswer> answers,
        @Nullable DecisionUsage usage
) {

    public Optional<Double> noul(String questionId) {
        return Optional.ofNullable(answers.get(questionId)).map(DecisionAnswer::noul);
    }

    public Optional<DecisionAnswer> answer(String questionId) {
        return Optional.ofNullable(answers.get(questionId));
    }

    public DecisionUsage usageOrNone() {
        return usage != null ? usage : DecisionUsage.NONE;
    }
}
