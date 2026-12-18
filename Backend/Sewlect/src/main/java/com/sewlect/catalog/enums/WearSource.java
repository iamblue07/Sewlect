package com.sewlect.catalog.enums;

import java.util.Locale;

public enum WearSource {
    RULE,
    KEYWORD,
    JUDGE;

    public String summaryKey() {
        return name().toLowerCase(Locale.ROOT);
    }
}
