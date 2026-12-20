package com.sewlect.common.persistence.support;

import java.util.Comparator;
import java.util.UUID;

public final class DatabaseUuidOrder {

    public static final Comparator<UUID> COMPARATOR = Comparator
            .comparing(UUID::getMostSignificantBits, Long::compareUnsigned)
            .thenComparing(UUID::getLeastSignificantBits, Long::compareUnsigned);

    private DatabaseUuidOrder() {
    }

    public static boolean isAfter(UUID id, UUID cursor) {
        return COMPARATOR.compare(id, cursor) > 0;
    }
}
