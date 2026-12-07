package com.sewlect.catalog.enums;

public enum AuditAttribute {
    GENDER("gender", CatalogField.GENDER),
    ARTICLE_TYPE("article_type", CatalogField.ARTICLE_TYPE),
    BASE_COLOUR("base_colour", CatalogField.BASE_COLOUR),
    USAGE("usage", CatalogField.USAGE);

    private final String stateKey;
    private final CatalogField field;

    AuditAttribute(String stateKey, CatalogField field) {
        this.stateKey = stateKey;
        this.field = field;
    }

    public String stateKey() {
        return stateKey;
    }

    public CatalogField field() {
        return field;
    }
}
