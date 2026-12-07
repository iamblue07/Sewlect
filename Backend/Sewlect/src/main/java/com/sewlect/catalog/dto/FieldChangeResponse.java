package com.sewlect.catalog.dto;

import com.sewlect.catalog.enums.CatalogField;
import org.jspecify.annotations.Nullable;

public record FieldChangeResponse(
        CatalogField field,
        @Nullable String before,
        @Nullable String after
) {
}
