package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

import java.util.LinkedHashMap;
import java.util.Map;

@Component
@AllArgsConstructor
public class WearProfileMetaCodec {

    public static final String SOURCE = "source";
    public static final String CONFIDENCE = "confidence";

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
}
