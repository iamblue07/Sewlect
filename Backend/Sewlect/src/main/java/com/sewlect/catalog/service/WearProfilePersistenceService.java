package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Map;

@Service
@AllArgsConstructor
public class WearProfilePersistenceService {

    private final ProductRepository productRepository;
    private final WearProfileMetaCodec metaCodec;
    private final Clock clock;

    @Transactional
    public boolean save(WearProfileSubject subject, Map<WearAttribute, WearValue> values) {
        return productRepository.saveWearProfile(subject.id(), subject.articleType(), subject.usage(),
                subject.garmentRole().name(),
                name(values, WearAttribute.WARMTH),
                name(values, WearAttribute.FORMALITY_LEVEL),
                name(values, WearAttribute.TRADITION),
                name(values, WearAttribute.PATTERN_LEVEL),
                name(values, WearAttribute.LAYER_TYPE),
                name(values, WearAttribute.GARMENT_LENGTH),
                metaCodec.encode(values),
                LocalDateTime.now(clock)) == 1;
    }

    private static @Nullable String name(Map<WearAttribute, WearValue> values, WearAttribute attribute) {
        WearValue value = values.get(attribute);
        return value != null ? value.value().name() : null;
    }
}
