package com.sewlect.common.ai.support;

import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;

public final class ProviderErrorReasons {

    public static final int MAX_LENGTH = 300;

    private static final Pattern CONTROL_CHARACTERS = Pattern.compile("[\\p{Cntrl}\\p{Zl}\\p{Zp}]+");
    private static final Pattern WHITESPACE = Pattern.compile("\\s+");
    private static final List<String> REASON_FIELDS = List.of("error", "detail", "message", "msg");

    private ProviderErrorReasons() {
    }

    public static String fromBody(JsonMapper jsonMapper, @Nullable String body, int status) {
        String fallback = statusText(status);
        String reason = extract(jsonMapper, body);
        return sanitize(reason != null ? reason : fallback, fallback);
    }

    public static String sanitize(@Nullable String reason, String fallback) {
        if (reason == null) {
            return fallback;
        }
        String cleaned = WHITESPACE.matcher(CONTROL_CHARACTERS.matcher(reason).replaceAll(" ")).replaceAll(" ").strip();
        while (cleaned.endsWith(".")) {
            cleaned = cleaned.substring(0, cleaned.length() - 1).stripTrailing();
        }
        if (cleaned.isEmpty()) {
            return fallback;
        }
        return cleaned.length() > MAX_LENGTH ? cleaned.substring(0, MAX_LENGTH).stripTrailing() : cleaned;
    }

    public static String statusText(int status) {
        HttpStatus resolved = HttpStatus.resolve(status);
        return resolved != null ? resolved.getReasonPhrase() : "HTTP " + status;
    }

    private static @Nullable String extract(JsonMapper jsonMapper, @Nullable String body) {
        if (body == null || body.isBlank()) {
            return null;
        }
        String trimmed = body.strip();
        if (!trimmed.startsWith("{") && !trimmed.startsWith("[")) {
            return trimmed.startsWith("<") ? null : trimmed;
        }
        try {
            return find(jsonMapper.readTree(trimmed));
        } catch (JacksonException e) {
            return null;
        }
    }

    private static @Nullable String find(@Nullable JsonNode node) {
        if (node == null || node.isNull()) {
            return null;
        }
        if (node.isString()) {
            return node.asString();
        }
        if (node.isArray()) {
            List<String> parts = new ArrayList<>();
            node.forEach(element -> {
                String part = find(element);
                if (part != null && !part.isBlank()) {
                    parts.add(part);
                }
            });
            return parts.isEmpty() ? null : String.join("; ", parts);
        }
        if (node.isObject()) {
            for (String field : REASON_FIELDS) {
                String found = find(node.get(field));
                if (found != null && !found.isBlank()) {
                    return found;
                }
            }
        }
        return null;
    }
}
