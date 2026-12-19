package com.sewlect.feed.service;

import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.properties.FeedNewStylesProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedMix;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.FeedBatch;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.service.OutfitCandidateGenerator;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedNewStylesProperties.class)
public class FeedRefillComposer {

    private static final Set<UUID> NEUTRAL_STYLE_MATCH = Set.of();

    private final UserStylePreferenceQueryService userStylePreferenceQueryService;
    private final OutfitCandidateGenerator outfitCandidateGenerator;
    private final PopularFeedService popularFeedService;
    private final FeedEntryRepository feedEntryRepository;
    private final FeedRankingService feedRankingService;
    private final FeedMix feedMix;
    private final FeedNewStylesProperties newStylesProperties;
    private final OutfitGenerationProperties generationProperties;
    private final Random random;

    public FeedRefill compose(UserProfile profile) {
        UUID userId = profile.getUserId();
        Set<UUID> pickedTagIds = userStylePreferenceQueryService.findPreferredStyleTagIds(userId);
        Map<FeedSource, Integer> targets = feedMix.targets(generationProperties.batchSize());
        List<String> movedToForYou = new ArrayList<>();
        Set<UUID> takenOutfitIds = new HashSet<>();

        PopularOutfits popular = popularFeedService.pick(profile, targets.get(FeedSource.LIKED_BY_OTHERS));
        popular.outfits().forEach(outfit -> takenOutfitIds.add(outfit.getId()));
        int popularShortfall = targets.get(FeedSource.LIKED_BY_OTHERS) - popular.outfits().size();
        if (popularShortfall > 0) {
            movedToForYou.add(popularShortfall + " for lack of popular outfits");
        }

        int newStylesTarget = targets.get(FeedSource.NEW_STYLES);
        Set<UUID> unpickedTagIds = newStylesTarget > 0 ? drawUnpickedTagIds(userId) : Set.of();
        GeneratedOutfits newStyles = unpickedTagIds.isEmpty()
                ? GeneratedOutfits.NONE
                : outfitCandidateGenerator.generate(profile,
                        FeedBatch.newStyles(newStylesTarget, unpickedTagIds, popular.itemSets()));
        List<Outfit> newStylesOutfits = unqueued(userId, newStyles.outfits(), takenOutfitIds);
        int newStylesShortfall = newStylesTarget - newStylesOutfits.size();
        if (newStylesShortfall > 0) {
            movedToForYou.add(newStylesShortfall
                    + (unpickedTagIds.isEmpty() ? " for lack of unpicked tags" : " new styles not built"));
        }

        int forYouTarget = targets.get(FeedSource.FOR_YOU) + popularShortfall + newStylesShortfall;
        GeneratedOutfits forYou = forYouTarget > 0
                ? outfitCandidateGenerator.generate(profile,
                        FeedBatch.forYou(forYouTarget, pickedTagIds, newStyles.itemSets(), popular.itemSets()))
                : GeneratedOutfits.NONE;
        List<Outfit> forYouOutfits = unqueued(userId, forYou.outfits(), takenOutfitIds);

        Map<UUID, BigDecimal> rankScores = new HashMap<>();
        rankScores.putAll(rank(profile, forYouOutfits, pickedTagIds));
        rankScores.putAll(rank(profile, newStylesOutfits, NEUTRAL_STYLE_MATCH));
        rankScores.putAll(rank(profile, popular.outfits(), pickedTagIds));

        Map<FeedSource, List<Outfit>> groups = new EnumMap<>(FeedSource.class);
        groups.put(FeedSource.FOR_YOU, inRankOrder(forYouOutfits, rankScores));
        groups.put(FeedSource.NEW_STYLES, inRankOrder(newStylesOutfits, rankScores));
        groups.put(FeedSource.LIKED_BY_OTHERS, popular.outfits());

        Map<UUID, FeedSource> sources = new HashMap<>();
        Map<FeedSource, Integer> built = new EnumMap<>(FeedSource.class);
        groups.forEach((source, outfits) -> {
            outfits.forEach(outfit -> sources.put(outfit.getId(), source));
            built.put(source, outfits.size());
        });

        return new FeedRefill(FeedMix.interleave(groups), rankScores, sources, targets, built,
                List.copyOf(movedToForYou), newStyles.stats().plus(forYou.stats()));
    }

    private Set<UUID> drawUnpickedTagIds(UUID userId) {
        List<UUID> unpicked = new ArrayList<>(userStylePreferenceQueryService.findUnpickedStyleTagIds(userId));
        Collections.shuffle(unpicked, random);
        return Set.copyOf(unpicked.subList(0, Math.min(newStylesProperties.tagsPerRefill(), unpicked.size())));
    }

    private Map<UUID, BigDecimal> rank(UserProfile profile, List<Outfit> outfits, Set<UUID> styleTagIds) {
        return outfits.isEmpty() ? Map.of() : feedRankingService.rankScores(profile, outfits, styleTagIds);
    }

    private List<Outfit> inRankOrder(List<Outfit> outfits, Map<UUID, BigDecimal> rankScores) {
        List<Outfit> ordered = new ArrayList<>(outfits);
        ordered.sort(Comparator.comparing((Outfit outfit) -> rankScores.get(outfit.getId()),
                Comparator.nullsLast(Comparator.reverseOrder())));
        return List.copyOf(ordered);
    }

    private List<Outfit> unqueued(UUID userId, List<Outfit> candidates, Set<UUID> takenOutfitIds) {
        if (candidates.isEmpty()) {
            return List.of();
        }
        List<UUID> candidateIds = candidates.stream().map(Outfit::getId).toList();
        Set<UUID> queuedIds = new HashSet<>(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(userId, candidateIds));

        Map<UUID, Outfit> unqueued = new LinkedHashMap<>();
        for (Outfit outfit : candidates) {
            if (!queuedIds.contains(outfit.getId()) && takenOutfitIds.add(outfit.getId())) {
                unqueued.put(outfit.getId(), outfit);
            }
        }
        return List.copyOf(unqueued.values());
    }
}
