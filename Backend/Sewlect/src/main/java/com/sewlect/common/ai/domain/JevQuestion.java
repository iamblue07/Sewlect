package com.sewlect.common.ai.domain;

import com.fasterxml.jackson.annotation.JsonInclude;
import org.jspecify.annotations.Nullable;

import java.util.Map;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record JevQuestion(
        String type,
        String instructions,
        @Nullable Map<String, String> criteria
) {

    public static final String NOUL = "noul";
    public static final String CHOICE = "choice";

    public static JevQuestion noul(String instructions, String whenTrue, String whenFalse) {
        return new JevQuestion(NOUL, instructions, Map.of("true", whenTrue, "false", whenFalse));
    }

    public static JevQuestion choice(String instructions, Map<String, String> options) {
        return new JevQuestion(CHOICE, instructions, options);
    }
}
