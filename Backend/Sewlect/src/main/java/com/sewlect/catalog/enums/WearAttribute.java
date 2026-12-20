package com.sewlect.catalog.enums;

import com.sewlect.catalog.entity.Product;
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
import java.util.function.BiConsumer;
import java.util.function.Function;

public enum WearAttribute {
    WARMTH("warmth", "warmth", "warmth", Product::getWarmth,
            (product, value) -> product.setWarmth((Warmth) value)),
    FORMALITY_LEVEL("formalityLevel", "formality_level", "formality_level", Product::getFormalityLevel,
            (product, value) -> product.setFormalityLevel((FormalityLevel) value)),
    TRADITION("tradition", "tradition", "tradition", Product::getTradition,
            (product, value) -> product.setTradition((Tradition) value)),
    PATTERN_LEVEL("patternLevel", "pattern_level", "pattern_level", Product::getPatternLevel,
            (product, value) -> product.setPatternLevel((PatternLevel) value)),
    LAYER_TYPE("layerType", "layer_type", "layer_type", Product::getLayerType,
            (product, value) -> product.setLayerType((LayerType) value)),
    GARMENT_LENGTH("garmentLength", "garment_length", "garment_length", Product::getGarmentLength,
            (product, value) -> product.setGarmentLength((GarmentLength) value));

    private final String key;
    private final String questionId;
    private final String column;
    private final Function<Product, @Nullable Enum<?>> reader;
    private final BiConsumer<Product, Enum<?>> writer;

    WearAttribute(String key, String questionId, String column, Function<Product, @Nullable Enum<?>> reader,
                  BiConsumer<Product, Enum<?>> writer) {
        this.key = key;
        this.questionId = questionId;
        this.column = column;
        this.reader = reader;
        this.writer = writer;
    }

    public @Nullable Enum<?> read(Product product) {
        return reader.apply(product);
    }

    public void write(Product product, Enum<?> value) {
        writer.accept(product, value);
    }

    public String column() {
        return column;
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

    public List<String> optionNames(GarmentRole role) {
        return options(role).stream().map(Enum::name).toList();
    }

    public Optional<? extends Enum<?>> option(GarmentRole role, @Nullable String name) {
        if (name == null) {
            return Optional.empty();
        }
        return options(role).stream().filter(option -> option.name().equals(name)).findFirst();
    }
}
