package com.sewlect.catalog.enums;

import com.sewlect.common.taxonomy.enums.PinnedAttribute;
import org.jspecify.annotations.Nullable;

public enum AuditAttribute {
    GENDER("gender", CatalogField.GENDER, null),
    ARTICLE_TYPE("article_type", CatalogField.ARTICLE_TYPE, null),
    BASE_COLOUR("base_colour", CatalogField.BASE_COLOUR, null),
    USAGE("usage", CatalogField.USAGE, PinnedAttribute.USAGE);

    private final String stateKey;
    private final CatalogField field;
    private final @Nullable PinnedAttribute pinnable;

    AuditAttribute(String stateKey, CatalogField field, @Nullable PinnedAttribute pinnable) {
        this.stateKey = stateKey;
        this.field = field;
        this.pinnable = pinnable;
    }

    public String stateKey() {
        return stateKey;
    }

    public CatalogField field() {
        return field;
    }

    public @Nullable PinnedAttribute pinnable() {
        return pinnable;
    }
}
