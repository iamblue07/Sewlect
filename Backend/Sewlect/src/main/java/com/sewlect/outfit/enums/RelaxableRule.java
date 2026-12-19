package com.sewlect.outfit.enums;

import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Objects;

public enum RelaxableRule {
    WARMTH,
    FORMALITY;

    public static List<RelaxableRule> cleaned(@Nullable List<@Nullable RelaxableRule> rules) {
        if (rules == null) {
            return List.of();
        }
        return rules.stream().filter(Objects::nonNull).distinct().toList();
    }
}
