package com.sewlect.stylist.config;

import com.sewlect.stylist.properties.StylistProperties;
import io.swagger.v3.oas.models.OpenAPI;
import org.junit.jupiter.api.Test;
import org.springdoc.core.customizers.OpenApiCustomizer;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

class StylistOpenApiCustomizerTest {

    private final OpenApiCustomizer customizer = new StylistOpenApiConfig().stylistMessageLengthCustomizer(
            new StylistProperties(10, 1000, 60, Duration.ofMinutes(5), Duration.ofMinutes(10), 60000L, 20, 50,
                    Duration.ofHours(1)));

    @Test
    void aSpecWithoutTheSchema_isRefusedRatherThanLeftUnlimited() {
        assertThatThrownBy(() -> customizer.customise(new OpenAPI()))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("SendMessageRequest.content");
    }
}
