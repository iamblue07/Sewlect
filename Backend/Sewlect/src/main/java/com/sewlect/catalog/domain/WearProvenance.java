package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.WearSource;
import org.jspecify.annotations.Nullable;

public record WearProvenance(
        WearSource source,
        @Nullable Double confidence
) {
}
