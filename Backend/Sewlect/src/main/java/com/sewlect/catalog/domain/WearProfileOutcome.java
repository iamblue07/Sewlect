package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearAttribute;

import java.util.Map;

public record WearProfileOutcome(
        Map<WearAttribute, WearValue> values,
        boolean judged,
        long inputTokens,
        long outputTokens
) {

    public boolean changesValuesOf(Map<WearAttribute, WearValue> current) {
        for (WearAttribute attribute : WearAttribute.values()) {
            WearValue before = current.get(attribute);
            WearValue after = values.get(attribute);
            if ((before == null) != (after == null) || (before != null && before.value() != after.value())) {
                return true;
            }
        }
        return false;
    }
}
