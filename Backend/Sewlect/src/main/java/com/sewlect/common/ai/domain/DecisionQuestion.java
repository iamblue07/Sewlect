package com.sewlect.common.ai.domain;

import com.fasterxml.jackson.annotation.JsonInclude;
import org.jspecify.annotations.Nullable;

import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record DecisionQuestion(
        String type,
        String instructions,
        @Nullable Map<String, String> criteria
) {

    public static final String NOUL = "noul";
    public static final String CHOICE = "choice";

    public static DecisionQuestion noul(String instructions, String whenTrue, String whenFalse) {
        return new DecisionQuestion(NOUL, instructions, Map.of("true", whenTrue, "false", whenFalse));
    }

    public static DecisionQuestion choice(String instructions, Map<String, String> options) {
        return new DecisionQuestion(CHOICE, instructions, options);
    }
}
