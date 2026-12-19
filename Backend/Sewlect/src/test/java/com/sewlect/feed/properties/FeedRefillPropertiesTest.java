package com.sewlect.feed.properties;

import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.context.annotation.Configuration;

import static org.assertj.core.api.Assertions.assertThat;

class FeedRefillPropertiesTest {

    private final ApplicationContextRunner context = new ApplicationContextRunner()
            .withUserConfiguration(Config.class);

    @Test
    void zeroRecomposes_isAllowed() {
        context.withPropertyValues("feed.refill.max-recomposes=0").run(started ->
                assertThat(started.getBean(FeedRefillProperties.class).maxRecomposes()).isZero());
    }

    @Test
    void aNegativeCap_stopsTheStartup() {
        context.withPropertyValues("feed.refill.max-recomposes=-1").run(started -> assertThat(started).hasFailed());
    }

    @Configuration
    @EnableConfigurationProperties(FeedRefillProperties.class)
    static class Config {
    }
}
