package com.sewlect.outfit.engine;

import com.sewlect.outfit.service.OutfitPersistenceService;

import java.util.List;

public record AssemblyResult(
        List<OutfitPersistenceService.PersistenceCandidate> outfits,
        AssemblyStats stats
) {

    public AssemblyResult {
        outfits = List.copyOf(outfits);
    }
}
