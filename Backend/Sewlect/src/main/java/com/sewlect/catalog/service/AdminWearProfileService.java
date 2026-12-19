package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.dto.AdminWearProfileResponse;
import com.sewlect.catalog.dto.WearFactResponse;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class AdminWearProfileService {

    private final ProductRepository productRepository;
    private final WearProfileMetaCodec metaCodec;
    private final SecurityEventLogger securityEventLogger;

    @Transactional(readOnly = true)
    public AdminWearProfileResponse get(UUID productId) {
        return toResponse(productRepository.findById(productId).orElseThrow(() -> notFound(productId)));
    }

    @Transactional
    public AdminWearProfileResponse update(UUID productId, Map<WearAttribute, String> facts, UUID adminId) {
        Product product = productRepository.findForUpdate(productId).orElseThrow(() -> notFound(productId));
        Map<WearAttribute, Enum<?>> accepted = validate(product.getGarmentRole(), facts);
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.putAll(metaCodec.currentValues(product));
        List<String> changes = new ArrayList<>();
        accepted.forEach((attribute, value) -> {
            Enum<?> before = attribute.read(product);
            attribute.write(product, value);
            values.put(attribute, WearValue.manual(value));
            changes.add(attribute.key() + "=" + before + "->" + value.name());
        });
        product.setWearProfileMeta(metaCodec.encode(values));
        securityEventLogger.wearProfileEdited(adminId, productId, String.join(",", changes));
        return toResponse(product);
    }

    private static Map<WearAttribute, Enum<?>> validate(@Nullable GarmentRole role, Map<WearAttribute, String> facts) {
        Map<WearAttribute, Enum<?>> accepted = new EnumMap<>(WearAttribute.class);
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        facts.forEach((attribute, value) -> {
            String field = "facts." + attribute.name();
            if (role == null || !attribute.appliesTo(role)) {
                fieldErrors.put(field, "does not apply to " + (role == null ? "a product without a garment role"
                        : "a " + role.name() + " piece"));
                return;
            }
            attribute.option(role, value).ifPresentOrElse(option -> accepted.put(attribute, option),
                    () -> fieldErrors.put(field, "must be one of " + optionNames(attribute, role)));
        });
        if (!fieldErrors.isEmpty()) {
            throw new FieldValidationException(fieldErrors);
        }
        return accepted;
    }

    private AdminWearProfileResponse toResponse(Product product) {
        GarmentRole role = product.getGarmentRole();
        List<WearFactResponse> facts = new ArrayList<>();
        if (role != null) {
            Map<WearAttribute, WearValue> current = metaCodec.currentValues(product);
            for (WearAttribute attribute : WearAttribute.values()) {
                if (attribute.appliesTo(role)) {
                    WearValue value = current.get(attribute);
                    facts.add(new WearFactResponse(attribute, value != null ? value.value().name() : null,
                            value != null ? value.source() : null, value != null ? value.confidence() : null,
                            optionNames(attribute, role)));
                }
            }
        }
        return new AdminWearProfileResponse(product.getId(), product.getProductDisplayName(), product.getArticleType(),
                role, product.getWearProfiledAt(), List.copyOf(facts));
    }

    private static List<String> optionNames(WearAttribute attribute, GarmentRole role) {
        return attribute.options(role).stream().map(Enum::name).toList();
    }

    private static ResourceNotFoundException notFound(UUID productId) {
        return new ResourceNotFoundException("Product " + productId + " was not found");
    }
}
