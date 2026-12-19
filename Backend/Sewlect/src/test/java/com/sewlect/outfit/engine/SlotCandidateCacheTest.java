package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.rules.SlotConstraints;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anySet;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SlotCandidateCacheTest {

    private static final int LIMIT = 6;
    private static final int TOP_K = 2;

    @Mock
    private CompatibleSlotSearch slotSearch;

    private OutfitRules rules;
    private BatchVariety variety;
    private SlotCandidateCache cache;
    private List<Product> chosen;
    private float[] reference;
    private List<Product> bottoms;

    @BeforeEach
    void setUp() {
        rules = new OutfitRules();
        variety = new BatchVariety(FeedHistory.NONE, 2, 1, Integer.MAX_VALUE);
        AssemblyRequest request = AssemblyRequest.forSearch(Set.of("Unisex"), new BigDecimal("300"), 10, List.of(),
                Set.of());
        cache = new SlotCandidateCache(slotSearch, request, variety, LIMIT, TOP_K);
        chosen = List.of(InMemoryCatalog.piece(GarmentRole.TOP, "Shirts").build());
        reference = InMemoryCatalog.unitVector(new Random(1));
        bottoms = IntStream.range(0, LIMIT)
                .mapToObj(index -> InMemoryCatalog.piece(GarmentRole.BOTTOM, "Jeans").build())
                .toList();
        when(slotSearch.find(any(), anySet(), any(), isNull(), any(), anySet(), eq(LIMIT))).thenReturn(bottoms);
    }

    @Test
    void theSameSlotAskedAgain_isAnsweredFromTheFirstQuery() {
        List<Product> first = cache.find(bottomConstraints(), chosen, reference);
        List<Product> second = cache.find(bottomConstraints(), chosen, reference.clone());

        assertThat(second).isEqualTo(first).isEqualTo(bottoms);
        verify(slotSearch, times(1)).find(any(), anySet(), any(), isNull(), any(), anySet(), anyInt());
    }

    @Test
    void anotherReferenceOrOtherChosenPieces_askTheDatabaseAgain() {
        cache.find(bottomConstraints(), chosen, reference);
        cache.find(bottomConstraints(), chosen, InMemoryCatalog.unitVector(new Random(2)));
        cache.find(bottomConstraints(), List.of(InMemoryCatalog.piece(GarmentRole.TOP, "Shirts").build()), reference);

        verify(slotSearch, times(3)).find(any(), anySet(), any(), isNull(), any(), anySet(), anyInt());
    }

    @Test
    void otherConstraints_askTheDatabaseAgain() {
        cache.find(bottomConstraints(), chosen, reference);
        cache.find(SlotConstraints.builder(GarmentRole.BOTTOM).exclude(WearAttribute.WARMTH, Warmth.HEAVY).build(),
                chosen, reference);

        verify(slotSearch, times(2)).find(any(), anySet(), any(), isNull(), any(), anySet(), anyInt());
    }

    @Test
    void piecesUsedUpSinceTheQuery_areLeftOut_whileEnoughRemain() {
        cache.find(bottomConstraints(), chosen, reference);
        variety.record(List.of(bottoms.get(0).getId(), bottoms.get(1).getId()));

        List<Product> found = cache.find(bottomConstraints(), chosen, reference);

        assertThat(found).containsExactlyElementsOf(bottoms.subList(2, LIMIT));
        verify(slotSearch, times(1)).find(any(), anySet(), any(), isNull(), any(), anySet(), anyInt());
    }

    @Test
    void whenFewerThanHalfRemain_theDatabaseIsAskedAgainWithoutTheUsedPieces() {
        cache.find(bottomConstraints(), chosen, reference);
        Set<UUID> usedUp = Set.copyOf(InMemoryCatalog.ids(bottoms.subList(0, 4)));
        variety.record(usedUp);

        cache.find(bottomConstraints(), chosen, reference);

        verify(slotSearch, times(2)).find(any(), anySet(), any(), isNull(), any(), anySet(), anyInt());
        verify(slotSearch).find(any(), anySet(), any(), isNull(), any(), eq(usedUp), eq(LIMIT));
    }

    private SlotConstraints bottomConstraints() {
        return rules.allowedFor(GarmentRole.BOTTOM, chosen, Set.of());
    }
}
