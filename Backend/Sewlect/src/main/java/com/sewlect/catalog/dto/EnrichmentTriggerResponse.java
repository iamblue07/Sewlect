package com.sewlect.catalog.dto;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record EnrichmentTriggerResponse(
        boolean enriched,
        @Nullable UUID productId,
        @Nullable String productDisplayName
) {
}
