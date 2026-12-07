package com.sewlect.catalog.domain;

import com.sewlect.catalog.enums.CatalogField;
import org.jspecify.annotations.Nullable;

public record FieldChange(
        CatalogField field,
        @Nullable String before,
        @Nullable String after
) {
}
