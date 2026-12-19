package com.sewlect.feed.service;

import com.sewlect.feed.domain.FeedRefill;
import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.properties.FeedMixProperties;
import com.sewlect.feed.properties.FeedNewStylesProperties;
import com.sewlect.feed.repository.FeedEntryRepository;
import com.sewlect.feed.support.FeedMix;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserStylePreferenceQueryService;
import com.sewlect.outfit.domain.FeedBatch;
import com.sewlect.outfit.domain.GeneratedOutfits;
import com.sewlect.outfit.engine.AssemblyStats;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.properties.OutfitGenerationProperties;
import com.sewlect.outfit.service.OutfitCandidateGenerator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.entry;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anySet;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FeedRefillComposerTest {

    @Mock
    private UserStylePreferenceQueryService userStylePreferenceQueryService;

    @Mock
    private OutfitCandidateGenerator outfitCandidateGenerator;

    @Mock
    private PopularFeedService popularFeedService;

    @Mock
    private FeedEntryRepository feedEntryRepository;

    @Mock
    private FeedRankingService feedRankingService;

    private FeedRefillComposer composer;
    private final UUID userId = UUID.randomUUID();
    private final UserProfile profile = UserProfile.builder().userId(userId).build();
    private final Set<UUID> picked = Set.of(UUID.randomUUID());
    private final Set<UUID> unpicked = Set.of(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID());
    private final List<FeedBatch> batches = new ArrayList<>();
    private final Map<FeedBatch, GeneratedOutfits> results = new LinkedHashMap<>();

    @BeforeEach
    void setUp() {
        composer = new FeedRefillComposer(userStylePreferenceQueryService, outfitCandidateGenerator,
                popularFeedService, feedEntryRepository, feedRankingService,
                new FeedMix(new FeedMixProperties(6, 3, 1)), new FeedNewStylesProperties(2),
                new OutfitGenerationProperties(50, 500, new BigDecimal("0.10")), new Random(1));

        when(userStylePreferenceQueryService.findPreferredStyleTagIds(userId)).thenReturn(picked);
        when(outfitCandidateGenerator.generate(eq(profile), any())).thenAnswer(invocation -> {
            FeedBatch batch = invocation.getArgument(1);
            batches.add(batch);
            GeneratedOutfits generated = generated(batch.size());
            results.put(batch, generated);
            return generated;
        });
        when(feedRankingService.rankScores(eq(profile), anyList(), anySet())).thenAnswer(invocation ->
                invocation.<List<Outfit>>getArgument(1).stream()
                        .collect(Collectors.toMap(Outfit::getId, Outfit::getCompatibilityScore)));
    }

    @Test
    void compose_aBatchOfFifty_isThirtyFifteenFiveSpreadThrough() {
        unpickedTags(unpicked);
        popular(5, 5);

        FeedRefill refill = composer.compose(profile);

        assertThat(refill.built()).containsOnly(entry(FeedSource.FOR_YOU, 30), entry(FeedSource.NEW_STYLES, 15),
                entry(FeedSource.LIKED_BY_OTHERS, 5));
        assertThat(refill.movedToForYou()).isEmpty();
        List<FeedSource> order = refill.outfits().stream()
                .map(outfit -> refill.sources().get(outfit.getId())).toList();
        assertThat(order).hasSize(50);
        assertThat(IntStream.range(1, order.size()).noneMatch(i -> order.get(i) == FeedSource.LIKED_BY_OTHERS
                && order.get(i - 1) == FeedSource.LIKED_BY_OTHERS)).isTrue();
        assertThat(IntStream.range(3, order.size()).noneMatch(i -> order.subList(i - 3, i + 1).stream()
                .allMatch(source -> source == FeedSource.FOR_YOU))).isTrue();
    }

    @Test
    void compose_tooFewPopularOutfits_forYouCoversTheRest() {
        unpickedTags(unpicked);
        popular(5, 2);

        FeedRefill refill = composer.compose(profile);

        assertThat(refill.built()).containsOnly(entry(FeedSource.FOR_YOU, 33), entry(FeedSource.NEW_STYLES, 15),
                entry(FeedSource.LIKED_BY_OTHERS, 2));
        assertThat(refill.outfits()).hasSize(50);
        assertThat(refill.movedToForYou()).containsExactly("3 for lack of popular outfits");
    }

    @Test
    void compose_noUnpickedTags_forYouTakesTheNewStylesShare() {
        unpickedTags(Set.of());
        popular(5, 5);

        FeedRefill refill = composer.compose(profile);

        assertThat(refill.built()).containsEntry(FeedSource.FOR_YOU, 45).containsEntry(FeedSource.NEW_STYLES, 0);
        assertThat(refill.outfits()).hasSize(50);
        assertThat(refill.movedToForYou()).containsExactly("15 for lack of unpicked tags");
        assertThat(batches).singleElement().satisfies(batch -> assertThat(batch.startsOnlyWithThoseTags()).isFalse());
    }

    @Test
    void compose_eachSourceSeesWhatTheEarlierOnesTook() {
        unpickedTags(unpicked);
        PopularOutfits popular = popular(5, 5);

        composer.compose(profile);

        assertThat(batches).hasSize(2);
        FeedBatch newStyles = batches.get(0);
        assertThat(newStyles.startsOnlyWithThoseTags()).isTrue();
        assertThat(newStyles.startStyleTagIds()).hasSize(2).isSubsetOf(unpicked);
        assertThat(newStyles.shownItemSets()).containsExactlyElementsOf(popular.itemSets());
        FeedBatch forYou = batches.get(1);
        assertThat(forYou.startStyleTagIds()).isEqualTo(picked);
        assertThat(forYou.builtItemSets()).containsExactlyElementsOf(results.get(newStyles).itemSets());
        assertThat(forYou.shownItemSets()).containsExactlyElementsOf(popular.itemSets());
    }

    @Test
    void compose_newStylesRankWithANeutralStyleMatch() {
        unpickedTags(unpicked);
        popular(5, 0);

        composer.compose(profile);

        verify(feedRankingService).rankScores(profile, results.get(batches.get(0)).outfits(), Set.of());
        verify(feedRankingService).rankScores(profile, results.get(batches.get(1)).outfits(), picked);
    }

    @Test
    void compose_leavesOutWhatIsAlreadyQueued() {
        unpickedTags(Set.of());
        popular(5, 0);
        when(feedEntryRepository.findOutfitIdsByUserIdAndOutfitIdIn(eq(userId), anyList()))
                .thenAnswer(invocation -> invocation.<List<UUID>>getArgument(1).subList(0, 2));

        FeedRefill refill = composer.compose(profile);

        assertThat(refill.outfits()).hasSize(48);
        assertThat(refill.sources()).hasSize(48);
    }

    private void unpickedTags(Set<UUID> tags) {
        when(userStylePreferenceQueryService.findUnpickedStyleTagIds(userId)).thenReturn(List.copyOf(tags));
    }

    private PopularOutfits popular(int asked, int available) {
        GeneratedOutfits generated = generated(available);
        PopularOutfits popular = new PopularOutfits(generated.outfits(), generated.itemSets());
        when(popularFeedService.pick(profile, asked)).thenReturn(popular);
        return popular;
    }

    private static GeneratedOutfits generated(int count) {
        List<Outfit> outfits = IntStream.range(0, count)
                .<Outfit>mapToObj(i -> Outfit.builder().id(UUID.randomUUID())
                        .compatibilityScore(new BigDecimal("0.7")).build())
                .toList();
        return new GeneratedOutfits(outfits, IntStream.range(0, count)
                .<Set<UUID>>mapToObj(i -> Set.of(UUID.randomUUID())).toList(), new AssemblyStats(count, 0, 0, 0));
    }
}
