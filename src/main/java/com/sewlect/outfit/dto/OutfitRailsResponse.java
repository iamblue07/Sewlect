package com.sewlect.outfit.dto;

import java.util.List;
import java.util.UUID;

public record OutfitRailsResponse(
        UUID outfitId,
        List<RailResponse> rails
) {
}
