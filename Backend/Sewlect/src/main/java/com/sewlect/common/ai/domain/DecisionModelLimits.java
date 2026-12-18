package com.sewlect.common.ai.domain;

import java.util.Map;

public record DecisionModelLimits(int maxQuestions, int maxChoiceOptions) {

    public static final String DREX_MAX_V2 = "nace-ai/drex-max-v2";
    public static final DecisionModelLimits DEFAULT = new DecisionModelLimits(16, 52);

    private static final Map<String, DecisionModelLimits> BY_MODEL = Map.of(
            DREX_MAX_V2, new DecisionModelLimits(16, 52));

    public static DecisionModelLimits of(String model) {
        return BY_MODEL.getOrDefault(model, DEFAULT);
    }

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
