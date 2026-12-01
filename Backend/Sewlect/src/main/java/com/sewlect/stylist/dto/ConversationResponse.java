package com.sewlect.stylist.dto;

import com.sewlect.stylist.enums.ConversationStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ConversationResponse(
        UUID conversationId,
        @Nullable String title,
        ConversationStatus status,
        int userTurnsRemaining,
        List<MessageResponse> messages,
        Instant createdAt,
        Instant updatedAt,
        @Nullable Instant completedAt
) {
}
