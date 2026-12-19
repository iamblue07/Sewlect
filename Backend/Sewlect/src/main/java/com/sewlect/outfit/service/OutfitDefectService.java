package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.outfit.entity.OutfitItem;
import com.sewlect.outfit.enums.OutfitDefect;
import com.sewlect.outfit.repository.OutfitItemRepository;
import com.sewlect.outfit.rules.OutfitRules;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collection;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class OutfitDefectService {

    private final OutfitItemRepository outfitItemRepository;
    private final OutfitRules outfitRules;

    @Transactional(readOnly = true)
    public Map<OutfitDefect, List<UUID>> findDefects(Collection<UUID> outfitIds) {
        Map<OutfitDefect, List<UUID>> defects = new EnumMap<>(OutfitDefect.class);
        if (outfitIds.isEmpty()) {
            return defects;
        }
        Map<UUID, List<Product>> productsByOutfit = new LinkedHashMap<>();
        for (OutfitItem item : outfitItemRepository.findByOutfitIdIn(outfitIds)) {
            productsByOutfit.computeIfAbsent(item.getOutfit().getId(), ignored -> new ArrayList<>())
                    .add(item.getProduct());
        }
        productsByOutfit.forEach((outfitId, products) -> defectOf(products)
                .ifPresent(defect -> defects.computeIfAbsent(defect, ignored -> new ArrayList<>()).add(outfitId)));
        return defects;
    }

    private Optional<OutfitDefect> defectOf(List<Product> products) {
        if (products.stream().anyMatch(Product::isRetired)) {
            return Optional.of(OutfitDefect.RETIRED);
        }
        if (products.stream().anyMatch(product -> product.getWearProfiledAt() == null)) {
            return Optional.of(OutfitDefect.UNPROFILED);
        }
        return outfitRules.passes(products, Set.of())
                ? Optional.empty()
                : Optional.of(OutfitDefect.RULE_BREAKING);
    }
}
