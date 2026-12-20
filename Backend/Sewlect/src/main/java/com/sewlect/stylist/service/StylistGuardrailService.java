package com.sewlect.stylist.service;

import com.sewlect.common.ai.domain.SafetyVerdict;
import com.sewlect.common.ai.service.ContentSafetyService;
import com.sewlect.common.exception.BadRequestException;
import com.sewlect.common.exception.ContentPolicyViolationException;
import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.common.ratelimit.domain.RateLimitUsage;
import com.sewlect.stylist.enums.StylistStrikeReason;
import com.sewlect.stylist.properties.StylistGuardrailProperties;
import com.sewlect.stylist.properties.StylistProperties;
import com.sewlect.stylist.support.StylistInputSanitizer;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(StylistGuardrailProperties.class)
public class StylistGuardrailService {


    private final RateLimiter rateLimiter;
    private final ContentSafetyService contentSafetyService;
    private final StylistInputSanitizer inputSanitizer;
    private final SecurityEventLogger securityEventLogger;
    private final StylistProperties properties;
    private final StylistGuardrailProperties guardrailProperties;
    private final Clock clock;

    public void admitConversation(UUID userId) {
        admitMessage(userId);
        consume(userId, guardrailProperties.dailyConversationPolicy(),
                "Daily limit of new stylist chats reached - try again tomorrow");
    }

    public void admitMessage(UUID userId) {
        if (rateLimiter.isExhausted(userId.toString(), guardrailProperties.pausePolicy())) {
            throw new RateLimitExceededException(
                    "The stylist is paused for this account after repeated blocked messages - try again later");
        }
        consume(userId, properties.messagePolicy(),
                "Stylist message limit exceeded - try again later");
        consume(userId, guardrailProperties.dailyMessagePolicy(),
                "Daily stylist message limit reached - try again tomorrow");
    }

    public @Nullable Instant pausedUntil(UUID userId) {
        RateLimitUsage usage = rateLimiter.usage(userId.toString(), guardrailProperties.pausePolicy());
        Duration remaining = usage.windowRemaining();
        return usage.used() == 0 || remaining == null ? null : clock.instant().plus(remaining);
    }

    public String prepareUserMessage(String rawContent) {
        String content = inputSanitizer.sanitize(rawContent);
        if (content.length() > properties.maxMessageLength()) {
            throw new BadRequestException(
                    "A message may be at most " + properties.maxMessageLength() + " characters long");
        }
        return content;
    }

    public void requireSafeUserMessage(UUID userId, String content) {
        SafetyVerdict verdict = contentSafetyService.checkUserMessage(content);
        if (verdict.safe()) {
            return;
        }
        securityEventLogger.stylistMessageBlocked(userId, verdict.categories());
        recordStrike(userId, StylistStrikeReason.BLOCKED_MESSAGE);
        throw new ContentPolicyViolationException(
                "This message can't be sent to the stylist - please keep the chat about outfits and styling");
    }

    public void recordDeclinedTurn(UUID userId) {
        recordStrike(userId, StylistStrikeReason.DECLINED_TURN);
    }

    private void recordStrike(UUID userId, StylistStrikeReason reason) {
        String subject = userId.toString();
        RateLimitPolicy strikePolicy = guardrailProperties.strikePolicy();
        securityEventLogger.stylistStrikeRecorded(userId, reason.name());
        rateLimiter.tryConsume(subject, strikePolicy);
        if (rateLimiter.isExhausted(subject, strikePolicy)) {
            rateLimiter.tryConsume(subject, guardrailProperties.pausePolicy());
            securityEventLogger.stylistPaused(userId, guardrailProperties.lockoutDuration());
        }
    }

    private void consume(UUID userId, RateLimitPolicy policy, String rejectionMessage) {
        if (!rateLimiter.tryConsume(userId.toString(), policy)) {
            throw new RateLimitExceededException(rejectionMessage);
        }
    }
}
