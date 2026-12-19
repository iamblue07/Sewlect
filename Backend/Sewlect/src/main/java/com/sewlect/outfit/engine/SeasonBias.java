package com.sewlect.outfit.engine;

import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.LocalDate;
import java.util.EnumSet;
import java.util.Set;

@Component
@AllArgsConstructor
@EnableConfigurationProperties(OutfitEngineProperties.class)
public class SeasonBias {

    private static final Set<Warmth> WINTER = EnumSet.of(Warmth.MEDIUM, Warmth.HEAVY);
    private static final Set<Warmth> SUMMER = EnumSet.of(Warmth.LIGHT);
    private static final Set<Warmth> MILD = EnumSet.of(Warmth.LIGHT, Warmth.MEDIUM);

    private final OutfitEngineProperties properties;
    private final Clock clock;

    public Set<Warmth> startWarmth(boolean matchCurrentSeason) {
        if (!matchCurrentSeason) {
            return Set.of();
        }
        OutfitEngineProperties.Season season = properties.season();
        int month = LocalDate.now(clock.withZone(season.zone())).getMonthValue();
        if (season.winterMonths().contains(month)) {
            return WINTER;
        }
        return season.summerMonths().contains(month) ? SUMMER : MILD;
    }
}
