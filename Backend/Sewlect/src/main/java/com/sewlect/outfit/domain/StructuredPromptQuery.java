package com.sewlect.outfit.domain;

import com.fasterxml.jackson.annotation.JsonSetter;
import com.fasterxml.jackson.annotation.Nulls;

import java.util.List;

public record StructuredPromptQuery(
        List<OutfitBlueprint> blueprints,
        @JsonSetter(nulls = Nulls.AS_EMPTY) boolean generic
) {
}
