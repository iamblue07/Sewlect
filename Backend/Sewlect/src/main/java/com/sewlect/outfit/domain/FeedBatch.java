package com.sewlect.outfit.domain;

import java.util.List;
import java.util.Set;
import java.util.UUID;

public record FeedBatch(
        int size,
        Set<UUID> startStyleTagIds,
        boolean startsOnlyWithThoseTags,
        List<Set<UUID>> builtItemSets,
        List<Set<UUID>> shownItemSets
) {

    public FeedBatch {
        startStyleTagIds = Set.copyOf(startStyleTagIds);
        builtItemSets = List.copyOf(builtItemSets);
        shownItemSets = List.copyOf(shownItemSets);
    }

    public static FeedBatch forYou(int size, Set<UUID> pickedStyleTagIds, List<Set<UUID>> builtItemSets,
                                   List<Set<UUID>> shownItemSets) {
        return new FeedBatch(size, pickedStyleTagIds, false, builtItemSets, shownItemSets);
    }

    public static FeedBatch newStyles(int size, Set<UUID> unpickedStyleTagIds, List<Set<UUID>> shownItemSets) {
        return new FeedBatch(size, unpickedStyleTagIds, true, List.of(), shownItemSets);
    }
}
