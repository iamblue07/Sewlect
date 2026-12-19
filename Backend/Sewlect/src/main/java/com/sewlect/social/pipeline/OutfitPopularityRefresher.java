package com.sewlect.social.pipeline;

import com.sewlect.social.service.OutfitPopularityService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@AllArgsConstructor
public class OutfitPopularityRefresher {

    private final OutfitPopularityService outfitPopularityService;

    @Scheduled(fixedDelayString = "${social.popularity.refresh-interval-ms}")
    public void refresh() {
        try {
            outfitPopularityService.refresh();
        } catch (RuntimeException e) {
            log.warn("Outfit popularity refresh failed; the next run catches up: {}", e.getMessage());
        }
    }
}
