package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Tradition;

import java.util.ArrayList;
import java.util.EnumSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

final class TraditionRule implements OutfitRule {

    private static final Set<Tradition> ETHNIC_ONLY = EnumSet.of(Tradition.ETHNIC);

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.TRADITION;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        Set<Tradition> core = coreTraditions(outfit);
        List<Product> offenders = new ArrayList<>();
        if (core.size() > 1) {
            outfit.clothing().filter(TraditionRule::takesPart).forEach(offenders::add);
        }
        if (core.equals(ETHNIC_ONLY)) {
            outfit.withRole(GarmentRole.OUTERWEAR)
                    .filter(piece -> piece.getTradition() != null && piece.getTradition() != Tradition.ETHNIC)
                    .forEach(offenders::add);
        } else {
            outfit.withRole(GarmentRole.FOOTWEAR, GarmentRole.ACCESSORY)
                    .filter(piece -> piece.getTradition() == Tradition.ETHNIC)
                    .forEach(offenders::add);
        }
        return OutfitPieces.ids(offenders);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        Set<Tradition> core = coreTraditions(chosen);
        if (role == GarmentRole.FOOTWEAR || role == GarmentRole.ACCESSORY) {
            if (!core.equals(ETHNIC_ONLY)) {
                slot.exclude(WearAttribute.TRADITION, Tradition.ETHNIC);
            }
            return;
        }
        if (core.isEmpty()) {
            if (chosen.any(GarmentRole.OUTERWEAR, piece -> piece.getTradition() == Tradition.UNIVERSAL)) {
                slot.exclude(WearAttribute.TRADITION, Tradition.ETHNIC);
            }
            return;
        }
        Tradition shared = core.iterator().next();
        if (shared == Tradition.ETHNIC && role == GarmentRole.OUTERWEAR) {
            slot.only(WearAttribute.TRADITION, Tradition.ETHNIC);
        } else {
            slot.only(WearAttribute.TRADITION, shared, Tradition.UNIVERSAL);
        }
    }

    private static Set<Tradition> coreTraditions(OutfitPieces outfit) {
        return outfit.clothing()
                .filter(TraditionRule::takesPart)
                .map(Product::getTradition)
                .filter(Objects::nonNull)
                .collect(Collectors.toCollection(() -> EnumSet.noneOf(Tradition.class)));
    }

    private static boolean takesPart(Product clothing) {
        return clothing.getTradition() != null && clothing.getTradition() != Tradition.UNIVERSAL;
    }
}
