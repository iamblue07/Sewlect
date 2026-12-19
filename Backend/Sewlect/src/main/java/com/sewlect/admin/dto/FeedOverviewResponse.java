package com.sewlect.admin.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record FeedOverviewResponse(
        @Schema(description = "Outfits with enough recent likes to be shown as \"Liked by others\"")
        long popularOutfits,
        @Schema(description = "When outfit popularity was last refreshed; null before the first refresh")
        @Nullable Instant popularityRefreshedAt
) {
}
