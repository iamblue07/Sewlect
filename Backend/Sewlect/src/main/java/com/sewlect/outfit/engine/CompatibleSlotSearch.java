package com.sewlect.outfit.engine;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.outfit.rules.SlotConstraints;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Component
@AllArgsConstructor
public class CompatibleSlotSearch {

    private final ProductSearchService productSearchService;

    public List<Product> find(SlotConstraints constraints, Set<String> genders, BigDecimal priceCeiling,
                              @Nullable String articleType, float[] reference, Set<UUID> excludedIds, int limit) {
        if (constraints.blocked()) {
            return List.of();
        }
        SlotQuery query = new SlotQuery(constraints.role(), genders, priceCeiling, constraints.queryFilters(),
                articleType, reference, excludedIds, limit);
        return productSearchService.findSlotCandidates(query).stream()
                .filter(constraints::admits)
                .toList();
    }
}
