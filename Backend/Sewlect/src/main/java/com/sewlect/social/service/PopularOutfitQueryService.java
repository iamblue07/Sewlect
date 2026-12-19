package com.sewlect.social.service;

import com.sewlect.social.domain.PopularitySummary;
import com.sewlect.social.repository.OutfitPopularityRepository;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
@Transactional(readOnly = true)
public class PopularOutfitQueryService {

    private final OutfitPopularityRepository outfitPopularityRepository;

    public List<UUID> findCandidateOutfitIds(UUID userId, BigDecimal priceCeiling, int minLikes, int limit) {
        if (limit <= 0) {
            return List.of();
        }
        return outfitPopularityRepository.findCandidateOutfitIds(userId, priceCeiling, minLikes, limit);
    }

    public PopularitySummary summary(int minLikes) {
        return new PopularitySummary(outfitPopularityRepository.countByLikesRecentGreaterThanEqual(minLikes),
                outfitPopularityRepository.findLatestRefresh().orElse(null));
    }
}
