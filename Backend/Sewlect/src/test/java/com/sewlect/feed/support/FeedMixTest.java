package com.sewlect.feed.support;

import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.properties.FeedMixProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.entry;

class FeedMixTest {

    private FeedMix mix;

    @BeforeEach
    void setUp() {
        mix = new FeedMix(new FeedMixProperties(6, 3, 1));
    }

    @Test
    void targets_splitABatchByShare() {
        assertThat(mix.targets(50)).containsOnly(entry(FeedSource.FOR_YOU, 30), entry(FeedSource.NEW_STYLES, 15),
                entry(FeedSource.LIKED_BY_OTHERS, 5));
    }

    @Test
    void targets_giveWhatIsLeftToTheLargestRemainders() {
        assertThat(mix.targets(7)).containsOnly(entry(FeedSource.FOR_YOU, 4), entry(FeedSource.NEW_STYLES, 2),
                entry(FeedSource.LIKED_BY_OTHERS, 1));
    }

    @Test
    void targets_aZeroShareGetsNothing() {
        assertThat(new FeedMix(new FeedMixProperties(1, 0, 0)).targets(50)).containsOnly(
                entry(FeedSource.FOR_YOU, 50), entry(FeedSource.NEW_STYLES, 0),
                entry(FeedSource.LIKED_BY_OTHERS, 0));
    }

    @Test
    void interleave_spreadsAFullMixAndKeepsEachGroupsOrder() {
        List<String> merged = FeedMix.interleave(groups(30, 15, 5));

        assertThat(merged).hasSize(50);
        assertThat(merged.stream().filter(item -> item.startsWith("F"))).containsExactlyElementsOf(items("F", 30));
        assertThat(merged.stream().filter(item -> item.startsWith("N"))).containsExactlyElementsOf(items("N", 15));
        assertThat(merged.stream().filter(item -> item.startsWith("L"))).containsExactlyElementsOf(items("L", 5));
        assertThat(IntStream.range(1, merged.size())
                .noneMatch(i -> merged.get(i).startsWith("L") && merged.get(i - 1).startsWith("L"))).isTrue();
        assertThat(longestRun(merged, "F")).isLessThanOrEqualTo(3);
    }

    @Test
    void interleave_ofOneGroupIsThatGroup() {
        assertThat(FeedMix.interleave(groups(3, 0, 0))).containsExactly("F0", "F1", "F2");
        assertThat(FeedMix.<String>interleave(groups(0, 0, 0))).isEmpty();
    }

    private static Map<FeedSource, List<String>> groups(int forYou, int newStyles, int liked) {
        Map<FeedSource, List<String>> groups = new EnumMap<>(FeedSource.class);
        groups.put(FeedSource.FOR_YOU, items("F", forYou));
        groups.put(FeedSource.NEW_STYLES, items("N", newStyles));
        groups.put(FeedSource.LIKED_BY_OTHERS, items("L", liked));
        return groups;
    }

    private static List<String> items(String prefix, int count) {
        return IntStream.range(0, count).mapToObj(i -> prefix + i).toList();
    }

    private static int longestRun(List<String> merged, String prefix) {
        int longest = 0;
        int run = 0;
        for (String item : merged) {
            run = item.startsWith(prefix) ? run + 1 : 0;
            longest = Math.max(longest, run);
        }
        return longest;
    }
}
