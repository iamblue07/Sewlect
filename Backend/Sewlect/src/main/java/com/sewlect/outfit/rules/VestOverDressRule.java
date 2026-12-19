package com.sewlect.outfit.rules;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;

import java.util.List;
import java.util.UUID;

final class VestOverDressRule implements OutfitRule {

    @Override
    public OutfitRuleId id() {
        return OutfitRuleId.VEST_OVER_DRESS;
    }

    @Override
    public List<UUID> offenders(OutfitPieces outfit) {
        List<Product> vests = outfit.withRole(GarmentRole.OUTERWEAR).filter(VestOverDressRule::vest).toList();
        List<Product> fullBody = outfit.withRole(GarmentRole.FULL_BODY).toList();
        return vests.isEmpty() || fullBody.isEmpty() ? List.of() : OutfitPieces.ids(vests, fullBody);
    }

    @Override
    public void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot) {
        if (role == GarmentRole.OUTERWEAR && chosen.has(GarmentRole.FULL_BODY)) {
            slot.exclude(WearAttribute.LAYER_TYPE, LayerType.VEST);
        }
        if (role == GarmentRole.FULL_BODY && chosen.any(GarmentRole.OUTERWEAR, VestOverDressRule::vest)) {
            slot.block();
        }
    }

    private static boolean vest(Product outerwear) {
        return outerwear.getLayerType() == LayerType.VEST;
    }
}
