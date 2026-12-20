package com.sewlect;

import com.sewlect.admin.properties.AdminUserProperties;
import com.sewlect.catalog.properties.CatalogImportProperties;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.common.ai.properties.AiHttpProperties;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.feed.properties.FeedRankingProperties;
import com.sewlect.identity.properties.PasswordChangeProperties;
import com.sewlect.outfit.properties.OutfitRescoreProperties;
import com.sewlect.share.properties.ShareProperties;
import com.sewlect.social.properties.SocialProperties;
import com.sewlect.stylist.properties.StylistChatProperties;
import com.sewlect.tryon.properties.TryonHistoryProperties;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.support.PropertiesLoaderUtils;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;

class SettingsValidationTest {

    static Stream<Arguments> invalidValues() {
        return Stream.of(
                Arguments.of(AdminUserProperties.class, "admin.users.max-page-size=0"),
                Arguments.of(CatalogImportProperties.class, "catalog.import.batch-size=0"),
                Arguments.of(AiHttpProperties.class, "ai.http.connect-timeout="),
                Arguments.of(FeedRankingProperties.class, "feed.ranking.style-weight=1.5"),
                Arguments.of(PasswordChangeProperties.class, "identity.password-change.rate-limit=0"),
                Arguments.of(OutfitRescoreProperties.class, "outfit.rescore.chunk-size=0"),
                Arguments.of(ShareProperties.class, "share.description-limit=0"),
                Arguments.of(SocialProperties.class, "social.default-page-size=-1"),
                Arguments.of(StylistChatProperties.class, "stylist.chat.max-attempts=0"),
                Arguments.of(TryonHistoryProperties.class, "tryon.history.max-page-size=0"));
    }

    @ParameterizedTest(name = "{1}")
    @MethodSource("invalidValues")
    void anInvalidValue_failsTheStart(Class<?> record, String override) {
        runner(record).withPropertyValues(override).run(context -> assertThat(context).hasFailed());
    }

    @ParameterizedTest(name = "{1}")
    @MethodSource("invalidValues")
    void theShippedValues_areValid(Class<?> record, String ignored) {
        runner(record).run(context -> assertThat(context).hasNotFailed());
    }

    @Test
    void theShippedJudgeLimits_bindTheModelName() {
        runner(DeepInfraProperties.class).run(context -> {
            DeepInfraProperties.DecisionLimits limits = context.getBean(DeepInfraProperties.class).decisionLimits();

            assertThat(limits.models()).containsOnlyKeys(DecisionModelLimits.DREX_MAX_V2);
            assertThat(limits.of(DecisionModelLimits.DREX_MAX_V2)).isEqualTo(new DecisionModelLimits(16, 52));
            assertThat(limits.of("example/unlisted-judge")).isEqualTo(new DecisionModelLimits(16, 52));
        });
    }

    private static ApplicationContextRunner runner(Class<?> record) {
        String[] shipped = shippedProperties();
        ApplicationContextRunner runner = new ApplicationContextRunner().withPropertyValues(shipped);
        return switch (record.getSimpleName()) {
            case "AdminUserProperties" -> runner.withUserConfiguration(Admin.class);
            case "CatalogImportProperties" -> runner.withUserConfiguration(Catalog.class);
            case "AiHttpProperties" -> runner.withUserConfiguration(AiHttp.class);
            case "DeepInfraProperties" -> runner.withUserConfiguration(DeepInfra.class);
            case "FeedRankingProperties" -> runner.withUserConfiguration(Feed.class);
            case "PasswordChangeProperties" -> runner.withUserConfiguration(Identity.class);
            case "OutfitRescoreProperties" -> runner.withUserConfiguration(Outfit.class);
            case "ShareProperties" -> runner.withUserConfiguration(Share.class);
            case "SocialProperties" -> runner.withUserConfiguration(Social.class);
            case "StylistChatProperties" -> runner.withUserConfiguration(Stylist.class);
            case "TryonHistoryProperties" -> runner.withUserConfiguration(Tryon.class);
            default -> throw new IllegalArgumentException(record.getName());
        };
    }

    private static String[] shippedProperties() {
        try {
            return PropertiesLoaderUtils.loadAllProperties("application.properties").entrySet().stream()
                    .filter(entry -> !entry.getKey().toString().startsWith("spring."))
                    .map(entry -> entry.getKey() + "=" + entry.getValue())
                    .toArray(String[]::new);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @Configuration
    @EnableConfigurationProperties(AdminUserProperties.class)
    static class Admin {
    }

    @Configuration
    @EnableConfigurationProperties(CatalogImportProperties.class)
    static class Catalog {
    }

    @Configuration
    @EnableConfigurationProperties(AiHttpProperties.class)
    static class AiHttp {
    }

    @Configuration
    @EnableConfigurationProperties(DeepInfraProperties.class)
    static class DeepInfra {
    }

    @Configuration
    @EnableConfigurationProperties(FeedRankingProperties.class)
    static class Feed {
    }

    @Configuration
    @EnableConfigurationProperties(PasswordChangeProperties.class)
    static class Identity {
    }

    @Configuration
    @EnableConfigurationProperties(OutfitRescoreProperties.class)
    static class Outfit {
    }

    @Configuration
    @EnableConfigurationProperties(ShareProperties.class)
    static class Share {
    }

    @Configuration
    @EnableConfigurationProperties(SocialProperties.class)
    static class Social {
    }

    @Configuration
    @EnableConfigurationProperties(StylistChatProperties.class)
    static class Stylist {
    }

    @Configuration
    @EnableConfigurationProperties(TryonHistoryProperties.class)
    static class Tryon {
    }
}
