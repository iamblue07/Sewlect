package com.sewlect.catalog.enums;

import java.util.Locale;

public enum WearSource {
    RULE,
    KEYWORD,
    JUDGE,
    MANUAL;

    public boolean refreshedByRules() {
        return this == RULE || this == KEYWORD;
    }

    public String summaryKey() {
        return name().toLowerCase(Locale.ROOT);
    }
}
