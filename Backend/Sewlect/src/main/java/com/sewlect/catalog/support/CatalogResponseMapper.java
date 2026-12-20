package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.dto.AdminWearProfileResponse;
import com.sewlect.catalog.dto.WearFactResponse;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Component
@AllArgsConstructor
public class CatalogResponseMapper {

    private final WearProfileMetaCodec metaCodec;

    public AdminWearProfileResponse toWearProfile(Product product) {
        GarmentRole role = product.getGarmentRole();
        List<WearFactResponse> facts = new ArrayList<>();
        if (role != null) {
            Map<WearAttribute, WearValue> current = metaCodec.currentValues(product);
            for (WearAttribute attribute : WearAttribute.values()) {
                if (attribute.appliesTo(role)) {
                    WearValue value = current.get(attribute);
                    facts.add(new WearFactResponse(attribute, value != null ? value.value().name() : null,
                            value != null ? value.source() : null, value != null ? value.confidence() : null,
                            attribute.optionNames(role)));
                }
            }
        }
        return new AdminWearProfileResponse(product.getId(), product.getProductDisplayName(), product.getArticleType(),
                role, product.getWearProfiledAt(), List.copyOf(facts));
    }
}
