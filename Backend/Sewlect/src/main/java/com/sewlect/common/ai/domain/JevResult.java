package com.sewlect.common.ai.domain;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import org.jspecify.annotations.Nullable;

import java.util.Map;
import java.util.Optional;

@JsonIgnoreProperties(ignoreUnknown = true)
public record JevResult(
        @Nullable String model,
        Map<String, JevAnswer> answers,
        @Nullable JevUsage usage
) {

    public Optional<Double> noul(String questionId) {
        return Optional.ofNullable(answers.get(questionId)).map(JevAnswer::noul);
    }

    public Optional<JevAnswer> answer(String questionId) {
        return Optional.ofNullable(answers.get(questionId));
    }

    public JevUsage usageOrNone() {
        return usage != null ? usage : JevUsage.NONE;
    }
}
