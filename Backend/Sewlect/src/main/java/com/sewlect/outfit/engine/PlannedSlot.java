package com.sewlect.outfit.engine;

import com.sewlect.common.taxonomy.enums.GarmentRole;

public record PlannedSlot(
        GarmentRole role,
        float[] description
) {
}
