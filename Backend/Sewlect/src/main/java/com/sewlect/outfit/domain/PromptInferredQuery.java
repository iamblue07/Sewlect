package com.sewlect.outfit.domain;

import com.fasterxml.jackson.annotation.JsonSetter;
import com.fasterxml.jackson.annotation.Nulls;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;

public record PromptInferredQuery(
        List<OutfitBlueprint> blueprints,
        Set<String> genders,
        @Nullable BigDecimal budget,
        @JsonSetter(nulls = Nulls.AS_EMPTY) boolean generic
) {
}
