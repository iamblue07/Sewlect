package com.sewlect.stylist.dto;

import com.sewlect.stylist.enums.ConversationStatus;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TurnResponse(
        UUID conversationId,
        ConversationStatus status,
        int userTurnsRemaining,
        @Nullable MessageResponse userMessage,
        MessageResponse assistantMessage
) {
}
