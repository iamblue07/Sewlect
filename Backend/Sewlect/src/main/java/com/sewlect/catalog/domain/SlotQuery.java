package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.math.BigDecimal;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public record SlotQuery(
        GarmentRole role,
        Set<String> genders,
        BigDecimal priceCeiling,
        Map<WearAttribute, Set<String>> wearFilters,
        @Nullable String articleType,
        float[] reference,
        Set<UUID> excludedIds,
        int limit
) {

    public SlotQuery {
        genders = Set.copyOf(genders);
        wearFilters = Map.copyOf(wearFilters);
        excludedIds = Set.copyOf(excludedIds);
    }
}
