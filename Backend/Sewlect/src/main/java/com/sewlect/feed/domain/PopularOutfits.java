package com.sewlect.feed.domain;

import com.sewlect.outfit.entity.Outfit;

import java.util.List;
import java.util.Set;
import java.util.UUID;

public record PopularOutfits(
        List<Outfit> outfits,
        List<Set<UUID>> itemSets
) {

    public static final PopularOutfits NONE = new PopularOutfits(List.of(), List.of());

    public PopularOutfits {
        outfits = List.copyOf(outfits);
        itemSets = List.copyOf(itemSets);
    }
}
