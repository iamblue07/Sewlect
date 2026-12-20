package com.sewlect.stylist.properties;

import com.sewlect.common.ratelimit.RateLimitPolicy;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

import java.time.Duration;
import java.util.Locale;
import java.util.Map;

@Validated
@ConfigurationProperties(prefix = "stylist.guardrails")
public record StylistGuardrailProperties(
        @Positive int maxReplyLength,
        @Positive int maxTitleLength,
        @Positive int maxSummaryLength,
        @Positive int maxSearchPromptLength,
        @Positive int strikeLimit,
        @NotNull Duration strikeWindow,
        @NotNull Duration lockoutDuration,
        @Positive int dailyMessageLimit,
        @Positive int dailyConversationLimit,
        @NotEmpty Map<String, String> refusalMessages,
        @NotNull Duration dailyMessageWindow,
        @NotNull Duration dailyConversationWindow
) {

    public static final String DEFAULT_REFUSAL_LANGUAGE = "en";

    public RateLimitPolicy dailyMessagePolicy() {
        return new RateLimitPolicy("stylist-message-daily", dailyMessageLimit, dailyMessageWindow);
    }

    public RateLimitPolicy dailyConversationPolicy() {
        return new RateLimitPolicy("stylist-conversation-daily", dailyConversationLimit, dailyConversationWindow);
    }

    public RateLimitPolicy strikePolicy() {
        return new RateLimitPolicy("stylist-strike", strikeLimit, strikeWindow);
    }

    public RateLimitPolicy pausePolicy() {
        return new RateLimitPolicy("stylist-pause", 1, lockoutDuration);
    }

    public StylistGuardrailProperties {
        if (refusalMessages == null || !refusalMessages.containsKey(DEFAULT_REFUSAL_LANGUAGE)) {
            throw new IllegalArgumentException(
                    "stylist.guardrails.refusal-messages must contain an entry for " + DEFAULT_REFUSAL_LANGUAGE);
        }
        refusalMessages = Map.copyOf(refusalMessages);
    }

    public String refusalMessage(@Nullable Locale language) {
        if (language == null) {
            return refusalMessages.get(DEFAULT_REFUSAL_LANGUAGE);
        }
        return refusalMessages.getOrDefault(language.getLanguage(), refusalMessages.get(DEFAULT_REFUSAL_LANGUAGE));
    }
}
