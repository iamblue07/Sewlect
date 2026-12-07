package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.enums.AuditCheck;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Component
@AllArgsConstructor
public class CatalogAuditJsonCodec {

    private static final TypeReference<EnumMap<AuditCheck, Double>> CHECK_MAP_TYPE = new TypeReference<>() {
    };
    private static final TypeReference<List<AuditSuggestion>> SUGGESTIONS_TYPE = new TypeReference<>() {
    };
    private static final TypeReference<List<FieldChange>> CHANGES_TYPE = new TypeReference<>() {
    };

    private final JsonMapper jsonMapper;

    public String encodeChecks(Map<AuditCheck, Double> values) {
        return jsonMapper.writeValueAsString(values);
    }

    public Map<AuditCheck, Double> decodeChecks(String json) {
        return jsonMapper.readValue(json, CHECK_MAP_TYPE);
    }

    public String encodeSuggestions(List<AuditSuggestion> suggestions) {
        return jsonMapper.writeValueAsString(suggestions);
    }

    public List<AuditSuggestion> decodeSuggestions(String json) {
        return jsonMapper.readValue(json, SUGGESTIONS_TYPE);
    }

    public String encodeChanges(List<FieldChange> changes) {
        return jsonMapper.writeValueAsString(changes);
    }

    public List<FieldChange> decodeChanges(String json) {
        return jsonMapper.readValue(json, CHANGES_TYPE);
    }
}
