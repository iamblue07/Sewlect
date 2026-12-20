package com.sewlect.common.persistence.support;

import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.UUID;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;

class DatabaseUuidOrderTest {

    private static final UUID ZERO = new UUID(0, 0);
    private static final UUID LOW = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID MIDDLE = UUID.fromString("7fffffff-ffff-ffff-ffff-ffffffffffff");
    private static final UUID HIGH_HALF = UUID.fromString("80000000-0000-0000-0000-000000000000");
    private static final UUID LOW_HALF_HIGH_TAIL = UUID.fromString("00000000-0000-0000-8000-000000000000");
    private static final UUID TOP = UUID.fromString("ffffffff-ffff-ffff-ffff-ffffffffffff");

    @Test
    void sortsLikePostgresUnsignedBytesNotLikeJava() {
        List<UUID> sorted = Stream.of(TOP, HIGH_HALF, MIDDLE, LOW_HALF_HIGH_TAIL, LOW, ZERO)
                .sorted(DatabaseUuidOrder.COMPARATOR)
                .toList();

        assertThat(sorted).containsExactly(ZERO, LOW, LOW_HALF_HIGH_TAIL, MIDDLE, HIGH_HALF, TOP);
        assertThat(HIGH_HALF.compareTo(ZERO)).isNegative();
    }

    @Test
    void everyIdIsAfterTheZeroCursor() {
        assertThat(Stream.of(LOW, LOW_HALF_HIGH_TAIL, MIDDLE, HIGH_HALF, TOP))
                .allMatch(id -> DatabaseUuidOrder.isAfter(id, ZERO));
        assertThat(DatabaseUuidOrder.isAfter(ZERO, ZERO)).isFalse();
        assertThat(DatabaseUuidOrder.isAfter(MIDDLE, HIGH_HALF)).isFalse();
    }
}
