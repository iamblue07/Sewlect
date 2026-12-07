package com.sewlect.share.domain;

import org.jspecify.annotations.Nullable;

public record SharedPiece(
        String slot,
        String name,
        @Nullable String imageUrl,
        String price,
        boolean available
) {
}
