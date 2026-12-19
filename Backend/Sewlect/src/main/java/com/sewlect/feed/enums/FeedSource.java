package com.sewlect.feed.enums;

import io.swagger.v3.oas.annotations.media.Schema;

@Schema(enumAsRef = true, description = "Why an outfit is in the feed")
public enum FeedSource {
    FOR_YOU,
    NEW_STYLES,
    LIKED_BY_OTHERS
}
