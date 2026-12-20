package com.sewlect.common.persistence.support;

import org.jspecify.annotations.Nullable;

public final class PageSizes {

    private PageSizes() {
    }

    public static int clamp(@Nullable Integer requested, PageLimits limits) {
        if (requested == null || requested < 1) {
            return limits.defaultSize();
        }
        return Math.min(requested, limits.maxSize());
    }

    public static int clampToRange(@Nullable Integer requested, PageLimits limits) {
        int size = requested == null ? limits.defaultSize() : requested;
        return Math.clamp(size, 1, limits.maxSize());
    }
}
