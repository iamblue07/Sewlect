package com.sewlect.admin.dto;

import org.jspecify.annotations.Nullable;

public record EmbeddingShadowResponse(
        @Nullable String model,
        boolean previousActive,
        long filled,
        long total,
        boolean indexReady,
        boolean complete
) {
}
