package com.sewlect.feed.service;

import com.sewlect.feed.domain.PopularOutfits;
import com.sewlect.feed.properties.FeedPopularProperties;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.service.OutfitDefectService;
import com.sewlect.outfit.service.OutfitItemQueryService;
import com.sewlect.outfit.support.BudgetCeilingResolver;
import com.sewlect.social.service.PopularOutfitQueryService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PopularFeedServiceTest {

    private static final BigDecimal BUDGET = new BigDecimal("100");
    private static final BigDecimal CEILING = new BigDecimal("110");

    @Mock
    private PopularOutfitQueryService popularOutfitQueryService;

    @Mock
    private OutfitDefectService outfitDefectService;

    @Mock
    private OutfitItemQueryService outfitItemQueryService;

    @Mock
    private BudgetCeilingResolver budgetCeilingResolver;

    private PopularFeedService service;
    private final UUID userId = UUID.randomUUID();
    private final UserProfile profile = UserProfile.builder().userId(userId).averageBudgetPerOutfit(BUDGET).build();

    @BeforeEach
    void setUp() {
        service = new PopularFeedService(popularOutfitQueryService, outfitDefectService, outfitItemQueryService,
                budgetCeilingResolver, new FeedPopularProperties(2, 4));
    }

    @Test
    void pick_nothingAskedFor_readsNothing() {
        assertThat(service.pick(profile, 0)).isEqualTo(PopularOutfits.NONE);

        verifyNoInteractions(popularOutfitQueryService, outfitDefectService, outfitItemQueryService);
    }

    @Test
    void pick_takesTheMostPopularUpToTheCountInOrder() {
        UUID first = UUID.randomUUID();
        UUID second = UUID.randomUUID();
        UUID third = UUID.randomUUID();
        UUID piece = UUID.randomUUID();
        List<Outfit> outfits = List.of(Outfit.builder().id(first).build(), Outfit.builder().id(second).build());
        candidates(2, List.of(first, second, third));
        when(outfitDefectService.findDefects(List.of(first, second, third))).thenReturn(Map.of());
        when(outfitItemQueryService.findProductIdsForOutfits(List.of(first, second)))
                .thenReturn(Map.of(first, List.of(piece), second, List.of(piece)));
        when(outfitItemQueryService.findOutfitsInOrder(List.of(first, second))).thenReturn(outfits);

        PopularOutfits popular = service.pick(profile, 2);

        assertThat(popular.outfits()).containsExactlyElementsOf(outfits);
        assertThat(popular.itemSets()).containsExactly(Set.of(piece), Set.of(piece));
    }

    @ParameterizedTest
    @EnumSource(OutfitDefect.class)
    void pick_dropsAnOutfitWithADefect(OutfitDefect defect) {
        UUID broken = UUID.randomUUID();
        UUID sound = UUID.randomUUID();
        candidates(1, List.of(broken, sound));
        when(outfitDefectService.findDefects(List.of(broken, sound)))
                .thenReturn(Map.of(defect, List.of(broken)));
        when(outfitItemQueryService.findProductIdsForOutfits(List.of(sound))).thenReturn(Map.of(sound, List.of()));
        when(outfitItemQueryService.findOutfitsInOrder(List.of(sound)))
                .thenReturn(List.of(Outfit.builder().id(sound).build()));

        assertThat(service.pick(profile, 1).outfits()).extracting(Outfit::getId).containsExactly(sound);
    }

    @Test
    void pick_everyCandidateDefective_picksNothing() {
        UUID broken = UUID.randomUUID();
        candidates(1, List.of(broken));
        when(outfitDefectService.findDefects(List.of(broken))).thenReturn(
                Map.of(OutfitDefect.values()[0], List.of(broken)));

        assertThat(service.pick(profile, 1)).isEqualTo(PopularOutfits.NONE);
    }

    private void candidates(int count, List<UUID> outfitIds) {
        when(budgetCeilingResolver.resolve(BUDGET)).thenReturn(CEILING);
        when(popularOutfitQueryService.findCandidateOutfitIds(userId, CEILING, 2, count * 4)).thenReturn(outfitIds);
    }
}
