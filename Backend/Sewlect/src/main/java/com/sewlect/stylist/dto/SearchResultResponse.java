package com.sewlect.stylist.dto;

import com.sewlect.outfit.dto.OutfitResponse;
import com.sewlect.stylist.enums.StylistSearchStatus;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record SearchResultResponse(
        UUID searchId,
        int position,
        String title,
        boolean matchProfile,
        StylistSearchStatus status,
        @Nullable String errorMessage,
        @Nullable UUID queryId,
        List<OutfitResponse> outfits
) {
}
