package com.sewlect.catalog.domain;

import org.jspecify.annotations.Nullable;

public record EmbeddingShadowStatus(
        @Nullable String model,
        boolean previousActive,
        long filled,
        long total,
        boolean indexReady
) {

    public boolean complete() {
        return model != null && total > 0 && filled >= total && indexReady;
    }
}
