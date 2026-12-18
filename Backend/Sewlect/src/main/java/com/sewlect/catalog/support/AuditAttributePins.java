package com.sewlect.catalog.support;

import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.common.taxonomy.enums.PinnedAttribute;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.EnumMap;
import java.util.Map;
import java.util.Optional;

@Component
@AllArgsConstructor
public class AuditAttributePins {

    private final PinnedAttributeValues pinnedAttributeValues;

    public Optional<String> pin(@Nullable String articleType, AuditAttribute attribute) {
        PinnedAttribute pinnable = attribute.pinnable();
        return pinnable == null ? Optional.empty() : pinnedAttributeValues.pin(articleType, pinnable);
    }

    public boolean pinned(@Nullable String articleType, AuditAttribute attribute) {
        return pin(articleType, attribute).isPresent();
    }

    public Map<AuditAttribute, String> pins(@Nullable String articleType) {
        Map<AuditAttribute, String> pins = new EnumMap<>(AuditAttribute.class);
        for (AuditAttribute attribute : AuditAttribute.values()) {
            pin(articleType, attribute).ifPresent(value -> pins.put(attribute, value));
        }
        return pins;
    }
}
