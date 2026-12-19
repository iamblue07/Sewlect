package com.sewlect.outfit.domain;

import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;

import java.util.List;

public record GeneratedOutfits(
        List<Outfit> outfits,
        AssemblyStats stats
) {

    public GeneratedOutfits {
        outfits = List.copyOf(outfits);
    }
}
