package com.sewlect.outfit.support;

import com.sewlect.outfit.domain.OutfitItemView;
import com.sewlect.outfit.dto.PublicOutfitItemResponse;
import org.springframework.stereotype.Component;

@Component
public class OutfitResponseMapper {

    public PublicOutfitItemResponse toPublicItem(OutfitItemView item) {
        return new PublicOutfitItemResponse(
                item.productId(), item.productDisplayName(), item.imageUrl(), item.basePrice(), item.slot(),
                item.available());
    }
}
