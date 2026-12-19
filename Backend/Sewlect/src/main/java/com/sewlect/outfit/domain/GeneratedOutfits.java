package com.sewlect.outfit.domain;

import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;

import java.util.List;
import java.util.Set;
import java.util.UUID;

public record GeneratedOutfits(
        List<Outfit> outfits,
        List<Set<UUID>> itemSets,
        AssemblyStats stats
) {

    public static final GeneratedOutfits NONE =
            new GeneratedOutfits(List.of(), List.of(), new AssemblyStats(0, 0, 0, 0));

    public GeneratedOutfits {
        outfits = List.copyOf(outfits);
        itemSets = List.copyOf(itemSets);
    }
}
