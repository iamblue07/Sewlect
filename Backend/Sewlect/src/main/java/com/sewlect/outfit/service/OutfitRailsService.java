package com.sewlect.outfit.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.identity.entity.UserProfile;
import com.sewlect.identity.service.UserProfileQueryService;
import com.sewlect.outfit.domain.OutfitItemView;
import com.sewlect.outfit.domain.SlotEditTarget;
import com.sewlect.outfit.dto.AlternativeCandidateResponse;
import com.sewlect.outfit.dto.OutfitRailsResponse;
import com.sewlect.outfit.dto.RailResponse;
import com.sewlect.outfit.entity.OutfitItem;
import com.sewlect.outfit.properties.OutfitRailsProperties;
import com.sewlect.outfit.support.OutfitShapeValidator;
import com.sewlect.outfit.support.SlotEditTargetResolver;
import com.sewlect.outfit.support.SlotPriceCeilingResolver;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(OutfitRailsProperties.class)
public class OutfitRailsService {

    private static final List<GarmentRole> RAIL_ORDER = List.of(
            GarmentRole.OUTERWEAR,
            GarmentRole.TOP,
            GarmentRole.FULL_BODY,
            GarmentRole.BOTTOM,
            GarmentRole.FOOTWEAR,
            GarmentRole.ACCESSORY);

    private final OutfitItemQueryService outfitItemQueryService;
    private final UserProfileQueryService userProfileQueryService;
    private final SlotEditTargetResolver slotEditTargetResolver;
    private final SlotPriceCeilingResolver slotPriceCeilingResolver;
    private final GarmentAlternativesService garmentAlternativesService;
    private final OutfitShapeValidator outfitShapeValidator;
    private final OutfitRailsProperties properties;

    public OutfitRailsResponse getRails(UUID outfitId, UUID userId) {
        List<OutfitItem> items = outfitItemQueryService.findItems(outfitId);
        UserProfile profile = userProfileQueryService.getById(userId);
        BigDecimal outfitTotal = sumBasePrice(items);

        List<RailResponse> rails = new ArrayList<>();
        for (GarmentRole role : RAIL_ORDER) {
            Optional<OutfitItem> item = items.stream().filter(candidate -> candidate.getSlot() == role).findFirst();
            if (item.isPresent()) {
                rails.add(filledRail(outfitId, items, item.get(), profile, outfitTotal));
            } else if (outfitShapeValidator.isOptional(role)) {
                rails.add(emptyRail(outfitId, items, role, profile, outfitTotal));
            }
        }
        return new OutfitRailsResponse(outfitId, rails);
    }

    private RailResponse filledRail(UUID outfitId, List<OutfitItem> items, OutfitItem item,
                                    UserProfile profile, BigDecimal outfitTotal) {
        SlotEditTarget target = slotEditTargetResolver.forItem(outfitId, items, item.getId());
        OutfitItemView current = outfitItemQueryService.toItemView(item);
        return new RailResponse(item.getSlot(), item.getId(), current, current.removable(),
                alternatives(target, profile, outfitTotal));
    }

    private RailResponse emptyRail(UUID outfitId, List<OutfitItem> items, GarmentRole role,
                                   UserProfile profile, BigDecimal outfitTotal) {
        SlotEditTarget target = slotEditTargetResolver.forEmptySlot(outfitId, items, role);
        return new RailResponse(role, null, null, false, alternatives(target, profile, outfitTotal));
    }

    private List<AlternativeCandidateResponse> alternatives(SlotEditTarget target, UserProfile profile,
                                                            BigDecimal outfitTotal) {
        BigDecimal priceCeiling = slotPriceCeilingResolver.resolve(target, profile, outfitTotal);
        return garmentAlternativesService.listAlternatives(target, priceCeiling, properties.alternativesPerRail());
    }

    private BigDecimal sumBasePrice(List<OutfitItem> items) {
        return items.stream()
                .map(OutfitItem::getProduct)
                .map(Product::getBasePrice)
                .filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }
}
