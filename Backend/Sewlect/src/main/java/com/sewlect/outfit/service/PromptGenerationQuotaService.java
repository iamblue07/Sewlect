package com.sewlect.outfit.service;

import com.sewlect.common.exception.RateLimitExceededException;
import com.sewlect.common.ratelimit.RateLimitPolicy;
import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.service.UserReferenceQueryService;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.outfit.support.PromptRateLimitResolver;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
@AllArgsConstructor
public class PromptGenerationQuotaService {




    private final RateLimiter rateLimiter;
    private final PromptRateLimitResolver promptRateLimitResolver;
    private final OutfitPromptProperties properties;
    private final UserReferenceQueryService userReferenceQueryService;

    public void consumeGeneration(UUID userId, int count) {
        consume(userId, properties.generationPolicy(), count);
    }

    public void consumeRefinement(UUID userId) {
        consume(userId, properties.refinementPolicy(), 1);
    }

    private void consume(UUID userId, RateLimitPolicy policy, int permits) {
        User user = userReferenceQueryService.getById(userId);
        int limit = promptRateLimitResolver.resolveLimit(user);
        if (!rateLimiter.tryConsume(userId.toString(), policy.withLimit(limit), permits)) {
            throw RateLimitExceededException.generic();
        }
    }
}
