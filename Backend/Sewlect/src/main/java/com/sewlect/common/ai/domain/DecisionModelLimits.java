package com.sewlect.common.ai.domain;

import jakarta.validation.constraints.Positive;

public record DecisionModelLimits(@Positive int maxQuestions, @Positive int maxChoiceOptions) {

    public static final String DREX_MAX_V2 = "nace-ai/drex-max-v2";

    public void check(String model, DecisionRequest request) {
        if (request.questions().size() > maxQuestions) {
            throw new IllegalArgumentException("The judge request has " + request.questions().size()
                    + " questions; " + model + " allows at most " + maxQuestions);
        }
        request.questions().forEach((id, question) -> {
            int options = question.criteria() != null ? question.criteria().size() : 0;
            if (DecisionQuestion.CHOICE.equals(question.type()) && options > maxChoiceOptions) {
                throw new IllegalArgumentException("The judge question " + id + " has " + options
                        + " options; " + model + " allows at most " + maxChoiceOptions);
            }
        });
    }
}
