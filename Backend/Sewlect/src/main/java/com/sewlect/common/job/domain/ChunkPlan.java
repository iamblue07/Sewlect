package com.sewlect.common.job.domain;

import lombok.Builder;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;
import java.util.function.BiFunction;
import java.util.function.Function;

@Builder
public record ChunkPlan<T>(
        @Nullable UUID startAfter,
        int chunkSize,
        boolean limitedToRemaining,
        BiFunction<@Nullable UUID, Integer, List<T>> nextChunk,
        Function<T, UUID> idOf,
        @Nullable Function<UUID, String> checkpoint
) {
}
