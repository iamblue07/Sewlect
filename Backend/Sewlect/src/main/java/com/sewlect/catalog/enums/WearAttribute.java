package com.sewlect.catalog.enums;

import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;

public enum WearAttribute {
    WARMTH("warmth", "warmth"),
    FORMALITY_LEVEL("formalityLevel", "formality_level"),
    TRADITION("tradition", "tradition"),
    PATTERN_LEVEL("patternLevel", "pattern_level"),
    LAYER_TYPE("layerType", "layer_type"),
    GARMENT_LENGTH("garmentLength", "garment_length");

    private final String key;
    private final String questionId;

    WearAttribute(String key, String questionId) {
        this.key = key;
        this.questionId = questionId;
    }

    public String key() {
        return key;
    }

    public String questionId() {
        return questionId;
    }

    public boolean appliesTo(GarmentRole role) {
        return switch (this) {
            case LAYER_TYPE -> role == GarmentRole.TOP || role == GarmentRole.OUTERWEAR;
            case GARMENT_LENGTH -> role == GarmentRole.BOTTOM || role == GarmentRole.FULL_BODY;
            case WARMTH, FORMALITY_LEVEL, TRADITION, PATTERN_LEVEL -> true;
        };
    }

    public List<? extends Enum<?>> options(GarmentRole role) {
        if (!appliesTo(role)) {
            return List.of();
        }
        return switch (this) {
            case WARMTH -> role == GarmentRole.ACCESSORY
                    ? List.of(Warmth.values())
                    : Arrays.stream(Warmth.values()).filter(warmth -> warmth != Warmth.ANY).toList();
            case FORMALITY_LEVEL -> List.of(FormalityLevel.values());
            case TRADITION -> List.of(Tradition.values());
            case PATTERN_LEVEL -> List.of(PatternLevel.values());
            case LAYER_TYPE -> LayerType.forRole(role);
            case GARMENT_LENGTH -> List.of(GarmentLength.values());
        };
    }

    public Optional<? extends Enum<?>> option(GarmentRole role, @Nullable String name) {
        if (name == null) {
            return Optional.empty();
        }
        return options(role).stream().filter(option -> option.name().equals(name)).findFirst();
    }
}
