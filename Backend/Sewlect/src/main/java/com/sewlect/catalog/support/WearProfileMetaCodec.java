package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProvenance;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearSource;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

import java.util.Arrays;
import java.util.Collections;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;

@Component
@AllArgsConstructor
public class WearProfileMetaCodec {

    public static final String SOURCE = "source";
    public static final String CONFIDENCE = "confidence";

    private static final WearProvenance UNRECORDED = new WearProvenance(WearSource.JUDGE, null);

    private final JsonMapper jsonMapper;

    public String encode(Map<WearAttribute, WearValue> values) {
        Map<String, Map<String, Object>> meta = new LinkedHashMap<>();
        for (WearAttribute attribute : WearAttribute.values()) {
            WearValue value = values.get(attribute);
            if (value == null) {
                continue;
            }
            Map<String, Object> entry = new LinkedHashMap<>();
            entry.put(SOURCE, value.source().name());
            if (value.confidence() != null) {
                entry.put(CONFIDENCE, value.confidence());
            }
            meta.put(attribute.key(), entry);
        }
        return jsonMapper.writeValueAsString(meta);
    }

    public Map<WearAttribute, WearProvenance> decode(@Nullable String meta) {
        if (meta == null || meta.isBlank()) {
            return Map.of();
        }
        JsonNode root;
        try {
            root = jsonMapper.readTree(meta);
        } catch (JacksonException exception) {
            return Map.of();
        }
        Map<WearAttribute, WearProvenance> provenance = new EnumMap<>(WearAttribute.class);
        for (WearAttribute attribute : WearAttribute.values()) {
            JsonNode entry = root.get(attribute.key());
            if (entry != null && entry.isObject()) {
                source(entry).ifPresent(source -> provenance.put(attribute,
                        new WearProvenance(source, confidence(entry))));
            }
        }
        return Collections.unmodifiableMap(provenance);
    }

    public Map<WearAttribute, WearValue> currentValues(Product product) {
        Map<WearAttribute, WearProvenance> provenance = decode(product.getWearProfileMeta());
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        for (WearAttribute attribute : WearAttribute.values()) {
            Enum<?> value = attribute.read(product);
            if (value != null) {
                WearProvenance recorded = provenance.getOrDefault(attribute, UNRECORDED);
                values.put(attribute, new WearValue(value, recorded.source(), recorded.confidence()));
            }
        }
        return Collections.unmodifiableMap(values);
    }

    private static Optional<WearSource> source(JsonNode entry) {
        JsonNode source = entry.get(SOURCE);
        if (source == null || !source.isString()) {
            return Optional.empty();
        }
        return Arrays.stream(WearSource.values()).filter(value -> value.name().equals(source.asString())).findFirst();
    }

    private static @Nullable Double confidence(JsonNode entry) {
        JsonNode confidence = entry.get(CONFIDENCE);
        return confidence != null && confidence.isNumber() ? confidence.asDouble() : null;
    }
}
