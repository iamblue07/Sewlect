package com.sewlect.catalog.domain;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record StartPiece(
        UUID id,
        GarmentRole role,
        @Nullable String articleType,
        String primaryColor,
        @Nullable Warmth warmth,
        @Nullable UUID firstStyleTagId
) {
}
