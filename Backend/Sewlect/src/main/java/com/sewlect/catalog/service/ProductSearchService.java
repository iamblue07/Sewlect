package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.domain.StartPiece;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.repository.ProductSlotQueryRepository;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Warmth;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class ProductSearchService {

    private final ProductRepository productRepository;
    private final ProductSlotQueryRepository productSlotQueryRepository;

    public List<Product> findSlotCandidates(SlotQuery slot) {
        return productSlotQueryRepository.findCandidates(slot);
    }

    public List<StartPiece> findStartPieces(Set<GarmentRole> roles, Set<String> genders, BigDecimal priceCeiling) {
        if (roles.isEmpty() || genders.isEmpty()) {
            return List.of();
        }
        return productRepository.findStartPieces(roles.stream().map(GarmentRole::name).toList(), genders, priceCeiling)
                .stream()
                .map(row -> new StartPiece(row.getId(), GarmentRole.valueOf(row.getGarmentRole()), row.getArticleType(),
                        row.getPrimaryColor(), row.getWarmth() != null ? Warmth.valueOf(row.getWarmth()) : null,
                        row.getFirstStyleTagId()))
                .toList();
    }

    public Optional<Product> findById(UUID productId) {
        return productRepository.findById(productId);
    }
}
