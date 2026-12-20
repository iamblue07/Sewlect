package com.sewlect.stylist.config;

import com.sewlect.stylist.dto.SendMessageRequest;
import com.sewlect.stylist.dto.StartConversationRequest;
import com.sewlect.stylist.properties.StylistProperties;
import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.media.Schema;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Configuration
@EnableConfigurationProperties(StylistProperties.class)
public class StylistOpenApiConfig {

    private static final List<MessageField> MESSAGE_FIELDS = List.of(
            new MessageField(SendMessageRequest.class, "content"),
            new MessageField(StartConversationRequest.class, "message"));

    @Bean
    public OpenApiCustomizer stylistMessageLengthCustomizer(StylistProperties properties) {
        MESSAGE_FIELDS.forEach(StylistOpenApiConfig::requireComponent);
        return openApi -> MESSAGE_FIELDS.forEach(
                field -> property(openApi, field).setMaxLength(properties.maxMessageLength()));
    }

    private static void requireComponent(MessageField field) {
        boolean declared = Arrays.stream(field.request().getRecordComponents())
                .anyMatch(component -> component.getName().equals(field.name()));
        if (!declared) {
            throw missing(field);
        }
    }

    private static Schema<?> property(OpenAPI openApi, MessageField field) {
        Schema<?> schema = Optional.ofNullable(openApi.getComponents())
                .map(Components::getSchemas)
                .map(schemas -> schemas.get(field.request().getSimpleName()))
                .orElseThrow(() -> missing(field));
        Map<String, ?> properties = schema.getProperties();
        if (properties == null || !(properties.get(field.name()) instanceof Schema<?> property)) {
            throw missing(field);
        }
        return property;
    }

    private static IllegalStateException missing(MessageField field) {
        return new IllegalStateException(
                "No field " + field.request().getSimpleName() + "." + field.name() + " to limit");
    }

    private record MessageField(Class<? extends Record> request, String name) {
    }
}
