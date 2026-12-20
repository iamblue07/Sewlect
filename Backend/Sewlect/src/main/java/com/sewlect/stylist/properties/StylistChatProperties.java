package com.sewlect.stylist.properties;

import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "stylist.chat")
public record StylistChatProperties(
        @Positive int maxAttempts
) {
}
