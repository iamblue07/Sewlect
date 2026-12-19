package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.domain.RescoreOutcome;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.entity.OutfitItem;
import com.sewlect.outfit.properties.OutfitScoreProperties;
import com.sewlect.outfit.repository.OutfitItemRepository;
import com.sewlect.outfit.repository.OutfitRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OutfitRescoreServiceTest {

    @Mock
    private OutfitRepository outfitRepository;

    @Mock
    private OutfitItemRepository outfitItemRepository;

    private OutfitRescoreService service;
    private final List<OutfitItem> items = new ArrayList<>();

    @BeforeEach
    void setUp() {
        service = new OutfitRescoreService(outfitRepository, outfitItemRepository,
                new OutfitCompatibilityScorer(new OutfitScoreProperties(
                        new OutfitScoreProperties.Weights(0.45, 0.20, 0.15, 0.10, 0.10), 0.92, 0.6)));
    }

    @Test
    void countAndPage_askForOutfitsScoredBeforeTheCurrentVersion() {
        UUID after = UUID.randomUUID();
        when(outfitRepository.countScoredBeforeVersion(OutfitCompatibilityScorer.SCORE_VERSION)).thenReturn(7L);

        assertThat(service.countPending()).isEqualTo(7);
        service.findPendingAfter(null, 50);
        service.findPendingAfter(after, 50);

        verify(outfitRepository).findIdsScoredBeforeVersion(OutfitCompatibilityScorer.SCORE_VERSION,
                new UUID(0L, 0L), 50);
        verify(outfitRepository).findIdsScoredBeforeVersion(OutfitCompatibilityScorer.SCORE_VERSION, after, 50);
    }

    @Test
    void rescore_writesTheNewBreakdownAndVersionAndSkipsWhatCannotBeScored() {
        Outfit scorable = legacyOutfit();
        attach(scorable, profiled(GarmentRole.TOP, FormalityLevel.CASUAL), profiled(GarmentRole.BOTTOM,
                FormalityLevel.SMART));
        Outfit unprofiled = legacyOutfit();
        Product notYetProfiled = profiled(GarmentRole.FOOTWEAR, FormalityLevel.CASUAL);
        notYetProfiled.setWearProfiledAt(null);
        attach(unprofiled, profiled(GarmentRole.TOP, FormalityLevel.CASUAL), notYetProfiled);
        Outfit lonely = legacyOutfit();
        attach(lonely, profiled(GarmentRole.FULL_BODY, FormalityLevel.CASUAL));
        List<UUID> ids = List.of(scorable.getId(), unprofiled.getId(), lonely.getId());
        when(outfitItemRepository.findByOutfitIdIn(ids)).thenReturn(items);
        when(outfitRepository.findAllById(ids)).thenReturn(List.of(scorable, unprofiled, lonely));

        RescoreOutcome outcome = service.rescore(ids);

        assertThat(outcome.rescored()).containsExactly(scorable.getId());
        assertThat(outcome.skipped()).isEqualTo(2);
        assertThat(scorable.getScoreVersion()).isEqualTo(OutfitCompatibilityScorer.SCORE_VERSION);
        assertThat(scorable.getFormalityScore()).isEqualByComparingTo("0.6667");
        assertThat(scorable.getPatternScore()).isEqualByComparingTo("1.0000");
        assertThat(unprofiled.getScoreVersion()).isEqualTo((short) 1);
        assertThat(unprofiled.getFormalityScore()).isNull();
    }

    private void attach(Outfit outfit, Product... products) {
        for (Product product : products) {
            items.add(OutfitItem.builder().outfit(outfit).product(product).slot(product.getGarmentRole()).build());
        }
    }

    private static Outfit legacyOutfit() {
        return Outfit.builder().id(UUID.randomUUID()).scoreVersion((short) 1)
                .compatibilityScore(new BigDecimal("0.5000")).build();
    }

    private static Product profiled(GarmentRole role, FormalityLevel formality) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .primaryColor("Black")
                .formalityLevel(formality)
                .textEmbedding(new float[]{1f, 0f, 0f})
                .wearProfiledAt(LocalDateTime.of(2026, 12, 1, 9, 0))
                .build();
    }
}
