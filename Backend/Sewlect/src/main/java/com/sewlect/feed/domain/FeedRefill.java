package com.sewlect.feed.domain;

import com.sewlect.feed.enums.FeedSource;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record FeedRefill(
        List<Outfit> outfits,
        Map<UUID, BigDecimal> rankScores,
        Map<UUID, FeedSource> sources,
        Map<FeedSource, Integer> targets,
        Map<FeedSource, Integer> built,
        List<String> movedToForYou,
        AssemblyStats stats
) {
}
