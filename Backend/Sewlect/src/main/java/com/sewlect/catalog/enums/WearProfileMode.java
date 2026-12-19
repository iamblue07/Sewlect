package com.sewlect.catalog.enums;

import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.Optional;

public enum WearProfileMode {
    NEW(true, false),
    RULES(false, true),
    ALL(true, true);

    private final boolean includesUnprofiled;
    private final boolean includesProfiled;

    WearProfileMode(boolean includesUnprofiled, boolean includesProfiled) {
        this.includesUnprofiled = includesUnprofiled;
        this.includesProfiled = includesProfiled;
    }

    public boolean includesUnprofiled() {
        return includesUnprofiled;
    }

    public boolean includesProfiled() {
        return includesProfiled;
    }

    public boolean asksTheJudge() {
        return this != RULES;
    }

    public static Optional<WearProfileMode> parse(@Nullable String value) {
        if (value == null) {
            return Optional.of(NEW);
        }
        return Arrays.stream(values()).filter(mode -> mode.name().equals(value)).findFirst();
    }
}
