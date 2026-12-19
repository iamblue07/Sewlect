package com.sewlect.outfit.rules;

import com.sewlect.common.taxonomy.enums.GarmentRole;

import java.util.List;
import java.util.UUID;

interface OutfitRule {

    OutfitRuleId id();

    List<UUID> offenders(OutfitPieces outfit);

    void restrict(GarmentRole role, OutfitPieces chosen, SlotConstraints.Builder slot);
}
