package com.sewlect.feed.dto;

import com.sewlect.feed.entity.FeedEntry;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record FeedPage(List<FeedEntry> entries, @Nullable String nextCursor) {
}