package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearSource;
import org.jspecify.annotations.Nullable;

public record WearValue(
        Enum<?> value,
        WearSource source,
        @Nullable Double confidence
) {

    public static WearValue rule(Enum<?> value) {
        return new WearValue(value, WearSource.RULE, null);
    }

    public static WearValue keyword(Enum<?> value) {
        return new WearValue(value, WearSource.KEYWORD, null);
    }

    public static WearValue judge(Enum<?> value, @Nullable Double confidence) {
        return new WearValue(value, WearSource.JUDGE, confidence);
    }

    public static WearValue manual(Enum<?> value) {
        return new WearValue(value, WearSource.MANUAL, null);
    }

    public boolean manual() {
        return source == WearSource.MANUAL;
    }
}
