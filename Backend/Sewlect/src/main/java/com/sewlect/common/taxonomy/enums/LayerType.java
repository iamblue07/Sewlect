package com.sewlect.common.taxonomy.enums;

import java.util.Arrays;
import java.util.List;

public enum LayerType {
    UNDERLAYER(GarmentRole.TOP),
    COLLARED(GarmentRole.TOP),
    BULKY(GarmentRole.TOP),
    OPEN(GarmentRole.OUTERWEAR),
    VEST(GarmentRole.OUTERWEAR),
    HOODED(GarmentRole.OUTERWEAR),
    COAT(GarmentRole.OUTERWEAR);

    private final GarmentRole role;

    LayerType(GarmentRole role) {
        this.role = role;
    }

    public GarmentRole role() {
        return role;
    }

    public static List<LayerType> forRole(GarmentRole role) {
        return Arrays.stream(values()).filter(type -> type.role == role).toList();
    }
}
