package com.sewlect.share.domain;

import org.jspecify.annotations.Nullable;

import java.util.List;

public record SharedOutfitPage(
        String title,
        String description,
        String canonicalUrl,
        @Nullable String previewImageUrl,
        String total,
        @Nullable String likes,
        List<SharedPiece> pieces,
        @Nullable String openInAppUrl
) {

    // The number of cells in the share page's grid template.
    private static final int GRID_CAPACITY = 5;

    public List<SharedPiece> gridPieces() {
        return pieces.subList(0, Math.min(pieces.size(), GRID_CAPACITY));
    }
}
