package com.sewlect.stylist.dto;

import com.sewlect.stylist.enums.MessageRole;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record MessageResponse(
        UUID messageId,
        int sequence,
        MessageRole role,
        String content,
        @Nullable ProposalResponse proposal,
        Instant createdAt
) {
}
