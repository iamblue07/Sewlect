package com.sewlect.catalog.enums;

public enum ProductChangeKind {
    RETIRED,
    RESTORED,
    ROLE_CHANGED,
    ATTRIBUTES_CHANGED;

    public boolean invalidatesOutfits() {
        return this == RETIRED || this == ROLE_CHANGED;
    }
}
