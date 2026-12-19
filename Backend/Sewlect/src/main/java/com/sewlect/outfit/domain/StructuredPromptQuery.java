package com.sewlect.outfit.domain;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonSetter;
import com.fasterxml.jackson.annotation.Nulls;
import com.sewlect.outfit.enums.RelaxableRule;

import java.util.List;

public record StructuredPromptQuery(
        List<OutfitBlueprint> blueprints,
        @JsonSetter(nulls = Nulls.AS_EMPTY) boolean generic,
        @JsonFormat(with = JsonFormat.Feature.READ_UNKNOWN_ENUM_VALUES_AS_NULL)
        @JsonSetter(nulls = Nulls.AS_EMPTY) List<RelaxableRule> relaxedRules
) {

    public StructuredPromptQuery {
        relaxedRules = RelaxableRule.cleaned(relaxedRules);
    }

    public static StructuredPromptQuery unrelaxed(List<OutfitBlueprint> blueprints, boolean generic) {
        return new StructuredPromptQuery(blueprints, generic, List.of());
    }
}
