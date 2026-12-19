package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

class StartPieceSamplerTest {

    @Test
    void next_rotatesAcrossArticleTypeColourAndStyleBeforeRepeatingAny() {
        UUID minimalist = UUID.randomUUID();
        List<StartPiece> blackTees = pieces(30, "Tshirts", "Black", minimalist);
        List<StartPiece> redTees = pieces(1, "Tshirts", "Maroon", minimalist);
        List<StartPiece> charcoalShirts = pieces(1, "Shirts", "Charcoal", minimalist);
        List<StartPiece> whiteStreetTees = pieces(1, "Tshirts", "White", UUID.randomUUID());
        List<StartPiece> pool = new ArrayList<>();
        pool.addAll(blackTees);
        pool.addAll(redTees);
        pool.addAll(charcoalShirts);
        pool.addAll(whiteStreetTees);
        StartPieceSampler sampler = new StartPieceSampler(pool, Set.of(), 0.8, new Random(9));

        Set<UUID> firstFour = new HashSet<>();
        for (int i = 0; i < 4; i++) {
            firstFour.add(sampler.next(id -> true).orElseThrow());
        }

        assertThat(firstFour).contains(redTees.getFirst().id(), charcoalShirts.getFirst().id(),
                whiteStreetTees.getFirst().id());
    }

    @Test
    void next_alwaysPreferringThePreferredStyles_drawsThemWhileTheyLast() {
        List<StartPiece> preferred = pieces(2, "Shirts", "Blue", UUID.randomUUID());
        List<StartPiece> others = pieces(20, "Tshirts", "Green", UUID.randomUUID());
        List<StartPiece> pool = new ArrayList<>(others);
        pool.addAll(preferred);
        Set<UUID> preferredIds = Set.of(preferred.get(0).id(), preferred.get(1).id());
        StartPieceSampler sampler = new StartPieceSampler(pool, preferredIds, 1.0, new Random(4));
        Set<UUID> used = new HashSet<>();

        UUID first = sampler.next(used::add).orElseThrow();
        UUID second = sampler.next(used::add).orElseThrow();
        UUID third = sampler.next(used::add).orElseThrow();

        assertThat(Set.of(first, second)).isEqualTo(preferredIds);
        assertThat(preferredIds).doesNotContain(third);
    }

    @Test
    void next_neverPreferring_ignoresThePreferredStyles() {
        List<StartPiece> preferred = pieces(1, "Shirts", "Blue", UUID.randomUUID());
        List<StartPiece> others = pieces(1, "Tshirts", "Green", UUID.randomUUID());
        List<StartPiece> pool = new ArrayList<>(others);
        pool.addAll(preferred);
        Random random = new Random(21);
        int preferredFirst = 0;
        for (int run = 0; run < 200; run++) {
            StartPieceSampler sampler = new StartPieceSampler(pool, Set.of(preferred.getFirst().id()), 0.0,
                    random);
            if (sampler.next(id -> true).orElseThrow().equals(preferred.getFirst().id())) {
                preferredFirst++;
            }
        }

        assertThat(preferredFirst).isBetween(60, 140);
    }

    @Test
    void anEmptyPool_isEmpty() {
        StartPieceSampler sampler = new StartPieceSampler(List.of(), Set.of(), 0.8, new Random(1));

        assertThat(sampler.isEmpty()).isTrue();
        assertThat(sampler.next(id -> true)).isEmpty();
    }

    private static List<StartPiece> pieces(int count, String articleType, String color, UUID styleTag) {
        return IntStream.range(0, count)
                .mapToObj(i -> new StartPiece(UUID.randomUUID(), GarmentRole.TOP, articleType, color, null, styleTag))
                .toList();
    }
}
