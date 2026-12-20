package com.sewlect.common.ratelimit;

import com.sewlect.common.security.properties.AuthRateLimitProperties;
import com.sewlect.common.security.properties.PublicApiRateLimitProperties;
import com.sewlect.feed.properties.FeedProperties;
import com.sewlect.identity.properties.PasswordChangeProperties;
import com.sewlect.outfit.properties.OutfitPromptProperties;
import com.sewlect.stylist.properties.StylistGuardrailProperties;
import com.sewlect.stylist.properties.StylistProperties;
import com.sewlect.tryon.properties.TryonProperties;
import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.boot.context.properties.source.MapConfigurationPropertySource;
import org.springframework.core.io.support.PropertiesLoaderUtils;

import java.io.IOException;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class RateLimitPolicyTest {

    private static final Map<String, String> WINDOWS = Map.ofEntries(
            Map.entry("auth.rate-limit.window", "101s"),
            Map.entry("public-api.rate-limit.window", "102s"),
            Map.entry("identity.password-change.window", "103s"),
            Map.entry("feed.reset-rate-limit-window", "104s"),
            Map.entry("feed.top-up-rate-limit-window", "105s"),
            Map.entry("outfit.prompt.rate-limit-window", "106s"),
            Map.entry("stylist.message-rate-limit-window", "107s"),
            Map.entry("stylist.guardrails.daily-message-window", "108s"),
            Map.entry("stylist.guardrails.daily-conversation-window", "109s"),
            Map.entry("stylist.guardrails.strike-window", "110s"),
            Map.entry("stylist.guardrails.lockout-duration", "111s"),
            Map.entry("tryon.rate-limit-window", "112s"));

    @Test
    void everyPolicy_hasItsOwnKeyAndTakesItsWindowFromTheSettings() throws IOException {
        List<RateLimitPolicy> policies = policies(binder(WINDOWS));

        assertThat(policies).extracting(RateLimitPolicy::operationKey).doesNotHaveDuplicates();
        assertThat(policies).extracting(RateLimitPolicy::operationKey, RateLimitPolicy::window)
                .containsExactly(
                        entry("auth-ip", 101),
                        entry("auth-email", 101),
                        entry("public-ip", 102),
                        entry("password-change", 103),
                        entry("feed-reset", 104),
                        entry("feed-top-up", 105),
                        entry("outfit-prompt-generation", 106),
                        entry("outfit-prompt-refinement", 106),
                        entry("stylist-message", 107),
                        entry("stylist-message-daily", 108),
                        entry("stylist-conversation-daily", 109),
                        entry("stylist-strike", 110),
                        entry("stylist-pause", 111),
                        entry("tryon-submit", 112));
    }

    private static org.assertj.core.groups.Tuple entry(String key, int seconds) {
        return org.assertj.core.api.Assertions.tuple(key, Duration.ofSeconds(seconds));
    }

    private static List<RateLimitPolicy> policies(Binder binder) {
        AuthRateLimitProperties auth = binder.bindOrCreate("auth.rate-limit", AuthRateLimitProperties.class);
        PublicApiRateLimitProperties publicApi =
                binder.bindOrCreate("public-api.rate-limit", PublicApiRateLimitProperties.class);
        PasswordChangeProperties password =
                binder.bindOrCreate("identity.password-change", PasswordChangeProperties.class);
        FeedProperties feed = binder.bindOrCreate("feed", FeedProperties.class);
        OutfitPromptProperties prompt = binder.bindOrCreate("outfit.prompt", OutfitPromptProperties.class);
        StylistProperties stylist = binder.bindOrCreate("stylist", StylistProperties.class);
        StylistGuardrailProperties guardrails =
                binder.bindOrCreate("stylist.guardrails", StylistGuardrailProperties.class);
        TryonProperties tryon = binder.bindOrCreate("tryon", TryonProperties.class);
        return List.of(auth.ipPolicy(), auth.emailPolicy(), publicApi.ipPolicy(), password.policy(),
                feed.resetPolicy(), feed.topUpPolicy(), prompt.generationPolicy(), prompt.refinementPolicy(),
                stylist.messagePolicy(), guardrails.dailyMessagePolicy(), guardrails.dailyConversationPolicy(),
                guardrails.strikePolicy(), guardrails.pausePolicy(), tryon.submitPolicy());
    }

    private static Binder binder(Map<String, String> overrides) throws IOException {
        Map<String, Object> properties = new LinkedHashMap<>();
        PropertiesLoaderUtils.loadAllProperties("application.properties")
                .forEach((key, value) -> {
                    if (!value.toString().contains("${")) {
                        properties.put(key.toString(), value);
                    }
                });
        properties.putAll(overrides);
        return new Binder(new MapConfigurationPropertySource(properties));
    }
}
