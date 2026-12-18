package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearAttribute;

import java.util.List;
import java.util.Map;

public record WearResolution(
        Map<WearAttribute, WearValue> settled,
        List<WearAttribute> open
) {
}
