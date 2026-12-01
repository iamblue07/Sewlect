package com.sewlect.outfit.dto;

import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.domain.OutfitItemView;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record RailResponse(
        GarmentRole role,
        @Nullable UUID itemId,
        @Nullable OutfitItemView current,
        boolean removable,
        List<AlternativeCandidateResponse> alternatives
) {
}
