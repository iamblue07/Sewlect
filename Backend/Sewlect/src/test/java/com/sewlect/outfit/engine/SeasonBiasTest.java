package com.sewlect.outfit.engine;

import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.properties.OutfitEngineProperties;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.Arrays;
import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class SeasonBiasTest {

    private static final ZoneId BUCHAREST = ZoneId.of("Europe/Bucharest");

    @ParameterizedTest(name = "{0} -> {1}")
    @CsvSource({
            "2026-01-15T12:00:00Z, 'MEDIUM,HEAVY'",
            "2026-07-15T12:00:00Z, LIGHT",
            "2026-04-15T12:00:00Z, 'LIGHT,MEDIUM'",
            "2026-10-15T12:00:00Z, 'LIGHT,MEDIUM'"
    })
    void startWarmth_followsTheMonthInTheConfiguredZone(String instant, String expected) {
        Set<Warmth> warmth = biasAt(Instant.parse(instant)).startWarmth(true);

        assertThat(warmth).containsExactlyInAnyOrder(parse(expected));
    }

    @Test
    void startWarmth_usesTheConfiguredZoneNotUtc() {
        Instant lateNovemberInUtc = Instant.parse("2026-11-30T23:30:00Z");

        assertThat(biasAt(lateNovemberInUtc).startWarmth(true)).containsExactlyInAnyOrder(Warmth.MEDIUM, Warmth.HEAVY);
    }

    @Test
    void startWarmth_whenTheShopperOptedOut_isUnrestricted() {
        assertThat(biasAt(Instant.parse("2026-01-15T12:00:00Z")).startWarmth(false)).isEmpty();
    }

    private static SeasonBias biasAt(Instant instant) {
        OutfitEngineProperties properties = new OutfitEngineProperties(0.7,
                new OutfitEngineProperties.Outerwear(0.1, 0.5, 0.9), 0.4, 40, 2,
                new OutfitEngineProperties.Feed(8, 0.05, 0.8, 200, 300, 4),
                new OutfitEngineProperties.Search(5, 0.03, 0.6),
                new OutfitEngineProperties.Season(BUCHAREST, List.of(12, 1, 2), List.of(6, 7, 8)));
        return new SeasonBias(properties, Clock.fixed(instant, ZoneOffset.UTC));
    }

    private static Warmth[] parse(String values) {
        return Arrays.stream(values.split(",")).map(Warmth::valueOf).toArray(Warmth[]::new);
    }
}
