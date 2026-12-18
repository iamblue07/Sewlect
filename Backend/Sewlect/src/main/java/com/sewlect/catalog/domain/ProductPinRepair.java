package com.sewlect.catalog.domain;

public record ProductPinRepair(
        boolean restored,
        int appliedRowsTrimmed,
        int appliedRowsDismissed
) {

    public static final ProductPinRepair NOTHING = new ProductPinRepair(false, 0, 0);
}
