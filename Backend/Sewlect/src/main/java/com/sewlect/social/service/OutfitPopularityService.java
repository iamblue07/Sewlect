package com.sewlect.social.service;

import com.sewlect.social.properties.SocialPopularityProperties;
import com.sewlect.social.repository.OutfitPopularityRepository;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;

@Slf4j
@Service
@AllArgsConstructor
@EnableConfigurationProperties(SocialPopularityProperties.class)
public class OutfitPopularityService {

    private final OutfitPopularityRepository outfitPopularityRepository;
    private final SocialPopularityProperties properties;
    private final Clock clock;

    @Transactional
    public void refresh() {
        LocalDateTime now = LocalDateTime.now(clock);
        int liked = outfitPopularityRepository.upsertLikeCounts(now.minusDays(properties.recentDays()), now);
        int removed = outfitPopularityRepository.deleteUnliked();
        log.debug("Outfit popularity refreshed: {} liked outfits, {} without likes removed", liked, removed);
    }
}
