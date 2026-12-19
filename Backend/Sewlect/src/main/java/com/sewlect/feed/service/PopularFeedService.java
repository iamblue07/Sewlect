package com.sewlect.feed.service;

import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.properties.FeedPopularProperties;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.outfit.service.OutfitDefectService;
import com.sewlect.outfit.service.OutfitItemQueryService;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.social.service.PopularOutfitQueryService;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(FeedPopularProperties.class)
public class PopularFeedService {

    private final PopularOutfitQueryService popularOutfitQueryService;
    private final OutfitDefectService outfitDefectService;
    private final OutfitItemQueryService outfitItemQueryService;
    private final BudgetCeilingResolver budgetCeilingResolver;
    private final FeedPopularProperties properties;

    public PopularOutfits pick(UserProfile profile, int count) {
        if (count <= 0) {
            return PopularOutfits.NONE;
        }
        List<UUID> candidateIds = popularOutfitQueryService.findCandidateOutfitIds(profile.getUserId(),
                budgetCeilingResolver.resolve(profile.getAverageBudgetPerOutfit()), properties.minLikes(),
                count * properties.overfetch());
        if (candidateIds.isEmpty()) {
            return PopularOutfits.NONE;
        }
        Set<UUID> defectiveIds = outfitDefectService.findDefects(candidateIds).values().stream()
                .flatMap(List::stream)
                .collect(Collectors.toSet());
        List<UUID> chosenIds = candidateIds.stream()
                .filter(outfitId -> !defectiveIds.contains(outfitId))
                .limit(count)
                .toList();
        if (chosenIds.isEmpty()) {
            return PopularOutfits.NONE;
        }
        Map<UUID, List<UUID>> productIds = outfitItemQueryService.findProductIdsForOutfits(chosenIds);
        return new PopularOutfits(outfitItemQueryService.findOutfitsInOrder(chosenIds),
                chosenIds.stream().map(outfitId -> Set.copyOf(productIds.get(outfitId))).toList());
    }
}
