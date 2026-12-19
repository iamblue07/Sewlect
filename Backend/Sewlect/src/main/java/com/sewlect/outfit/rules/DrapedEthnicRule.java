package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.Tradition;

import java.util.List;
import java.util.UUID;

final class DrapedEthnicRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.DRAPED_ETHNIC;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> draped = outfit.withRole(GarmentRole.FULL_BODY).filter(DrapedEthnicRule::draped).toList();
        List<Product> outerwear = outfit.withRole(GarmentRole.OUTERWEAR).toList();
        return draped.isEmpty() || outerwear.isEmpty() ? List.of() : OutfitPieces.ids(draped, outerwear);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (role == GarmentRole.OUTERWEAR && chosen.any(GarmentRole.FULL_BODY, DrapedEthnicRule::draped)) {
            slot.block();
        }
        if (role == GarmentRole.FULL_BODY && chosen.has(GarmentRole.OUTERWEAR)) {
            slot.excludeTogether(WearAttribute.TRADITION, Tradition.ETHNIC, WearAttribute.GARMENT_LENGTH,
                    GarmentLength.LONG);
        }
    }

    private static boolean draped(Product fullBody) {
        return fullBody.getTradition() == Tradition.ETHNIC && fullBody.getGarmentLength() == GarmentLength.LONG;
    }
}
