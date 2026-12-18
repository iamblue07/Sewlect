package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearAttribute;

import java.util.Map;

public record WearProfileOutcome(
        Map<WearAttribute, WearValue> values,
        boolean judged,
        long inputTokens,
        long outputTokens
) {
}
