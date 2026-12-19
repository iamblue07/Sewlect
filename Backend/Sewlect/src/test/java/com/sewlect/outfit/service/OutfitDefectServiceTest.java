package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.entity.Outfit;
import com.sewlect.outfit.entity.OutfitItem;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.repository.OutfitItemRepository;
import com.sewlect.outfit.rules.OutfitRules;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OutfitDefectServiceTest {

    private static final LocalDateTime PROFILED = LocalDateTime.of(2026, 12, 1, 9, 0);

    @Mock
    private OutfitItemRepository outfitItemRepository;

    private OutfitDefectService service;
    private final List<OutfitItem> items = new ArrayList<>();

    @BeforeEach
    void setUp() {
        service = new OutfitDefectService(outfitItemRepository, new OutfitRules());
    }

    @Test
    void findDefects_sortsEachBrokenOutfitUnderItsFirstDefect() {
        UUID healthy = outfit(piece(GarmentRole.TOP), piece(GarmentRole.BOTTOM), piece(GarmentRole.FOOTWEAR));
        Product retiredTop = piece(GarmentRole.TOP);
        retiredTop.setRetiredAt(PROFILED);
        Product unprofiledShoes = piece(GarmentRole.FOOTWEAR);
        unprofiledShoes.setWearProfiledAt(null);
        UUID retiredAndUnprofiled = outfit(retiredTop, piece(GarmentRole.BOTTOM), unprofiledShoes);
        UUID unprofiled = outfit(piece(GarmentRole.TOP), piece(GarmentRole.BOTTOM), unprofiledShoes);
        Product boldTop = piece(GarmentRole.TOP);
        boldTop.setPatternLevel(PatternLevel.BOLD);
        Product boldBottom = piece(GarmentRole.BOTTOM);
        boldBottom.setPatternLevel(PatternLevel.BOLD);
        UUID ruleBreaking = outfit(boldTop, boldBottom, piece(GarmentRole.FOOTWEAR));
        List<UUID> ids = List.of(healthy, retiredAndUnprofiled, unprofiled, ruleBreaking);
        when(outfitItemRepository.findByOutfitIdIn(ids)).thenReturn(items);

        assertThat(service.findDefects(ids))
                .containsOnlyKeys(OutfitDefect.RETIRED, OutfitDefect.UNPROFILED, OutfitDefect.RULE_BREAKING)
                .containsEntry(OutfitDefect.RETIRED, List.of(retiredAndUnprofiled))
                .containsEntry(OutfitDefect.UNPROFILED, List.of(unprofiled))
                .containsEntry(OutfitDefect.RULE_BREAKING, List.of(ruleBreaking));
    }

    @Test
    void findDefects_judgesTheRulesWithoutAnyRelaxation() {
        Product lightTop = piece(GarmentRole.TOP);
        lightTop.setWarmth(Warmth.LIGHT);
        Product heavyBoots = piece(GarmentRole.FOOTWEAR);
        heavyBoots.setWarmth(Warmth.HEAVY);
        UUID waivedInSearch = outfit(lightTop, piece(GarmentRole.BOTTOM), heavyBoots);
        when(outfitItemRepository.findByOutfitIdIn(List.of(waivedInSearch))).thenReturn(items);

        assertThat(service.findDefects(List.of(waivedInSearch)))
                .containsEntry(OutfitDefect.RULE_BREAKING, List.of(waivedInSearch));
    }

    @Test
    void findDefects_noOutfits_neverQueries() {
        assertThat(service.findDefects(List.of())).isEmpty();
        verifyNoInteractions(outfitItemRepository);
    }

    private UUID outfit(Product... products) {
        Outfit outfit = Outfit.builder().id(UUID.randomUUID()).build();
        for (Product product : products) {
            items.add(OutfitItem.builder().outfit(outfit).product(product).slot(product.getGarmentRole()).build());
        }
        return outfit.getId();
    }

    private static Product piece(GarmentRole role) {
        return Product.builder()
                .id(UUID.randomUUID())
                .garmentRole(role)
                .warmth(Warmth.MEDIUM)
                .patternLevel(PatternLevel.PLAIN)
                .wearProfiledAt(PROFILED)
                .build();
    }
}
