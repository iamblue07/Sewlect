package com.sewlect.feed.dto;

import org.jspecify.annotations.Nullable;

import java.util.List;

public record FeedResponse(
        List<FeedItemResponse> items,
        @Nullable String nextCursor
) {
}