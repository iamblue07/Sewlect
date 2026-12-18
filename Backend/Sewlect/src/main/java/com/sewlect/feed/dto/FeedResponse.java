package com.sewlect.feed.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record FeedResponse(
        List<FeedItemResponse> items,
        @Schema(description = "Pass it back to get the following page. Null only when nothing more can be produced "
                + "right now; calling again later, without a cursor or with the last one received, may produce more.")
        @Nullable String nextCursor
) {
}
