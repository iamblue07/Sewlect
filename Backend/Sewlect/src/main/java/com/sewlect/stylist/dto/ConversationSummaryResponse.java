package com.sewlect.stylist.dto;

import com.sewlect.stylist.enums.ConversationStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ConversationSummaryResponse(
        UUID conversationId,
        @Nullable String title,
        ConversationStatus status,
        Instant createdAt,
        Instant updatedAt
) {
}
