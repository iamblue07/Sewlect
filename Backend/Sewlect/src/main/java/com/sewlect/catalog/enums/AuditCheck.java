package com.sewlect.catalog.enums;

import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.Optional;

public enum AuditCheck {
    SINGLE_ITEM("single_item", null),
    NAME("name", null),
    GENDER("gender", AuditAttribute.GENDER),
    ARTICLE_TYPE("article_type", AuditAttribute.ARTICLE_TYPE),
    BASE_COLOUR("base_colour", AuditAttribute.BASE_COLOUR),
    USAGE("usage", AuditAttribute.USAGE);

    public static final double DEFAULT_THRESHOLD = 0.5;

    private final String questionId;
    private final @Nullable AuditAttribute attribute;

    AuditCheck(String questionId, @Nullable AuditAttribute attribute) {
        this.questionId = questionId;
        this.attribute = attribute;
    }

    public String questionId() {
        return questionId;
    }

    public @Nullable AuditAttribute attribute() {
        return attribute;
    }

    public static AuditCheck of(AuditAttribute attribute) {
        return Arrays.stream(values())
                .filter(check -> check.attribute == attribute)
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("No check for " + attribute));
    }

    public static Optional<AuditCheck> fromName(String name) {
        return Arrays.stream(values()).filter(check -> check.name().equals(name)).findFirst();
    }
}
