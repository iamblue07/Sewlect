package com.sewlect.catalog.domain;

import java.util.Map;
import java.util.UUID;

public record EmbeddingChunkResult(
        int succeeded,
        Map<UUID, String> failures
) {
}
