package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.dto.AdminWearProfileResponse;
import com.sewlect.catalog.dto.WearFactResponse;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearSource;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.CatalogResponseMapper;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import tools.jackson.databind.json.JsonMapper;

import java.time.LocalDateTime;
import java.util.EnumMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AdminWearProfileServiceTest {

    private static final LocalDateTime PROFILED = LocalDateTime.of(2026, 12, 10, 8, 0);

    @Mock
    private ProductRepository productRepository;

    @Mock
    private SecurityEventLogger securityEventLogger;

    private final WearProfileMetaCodec metaCodec = new WearProfileMetaCodec(JsonMapper.builder().build());
    private AdminWearProfileService service;
    private final UUID adminId = UUID.randomUUID();
    private Product shirt;

    @BeforeEach
    void setUp() {
        service = new AdminWearProfileService(productRepository, metaCodec, securityEventLogger,
                new CatalogResponseMapper(metaCodec));
        shirt = Product.builder()
                .id(UUID.randomUUID())
                .productDisplayName("Oxford shirt")
                .articleType("Shirts")
                .garmentRole(GarmentRole.TOP)
                .warmth(Warmth.LIGHT)
                .formalityLevel(FormalityLevel.CASUAL)
                .layerType(LayerType.COLLARED)
                .wearProfiledAt(PROFILED)
                .build();
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.put(WearAttribute.WARMTH, WearValue.rule(Warmth.LIGHT));
        values.put(WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.CASUAL, 0.62));
        values.put(WearAttribute.LAYER_TYPE, WearValue.rule(LayerType.COLLARED));
        shirt.setWearProfileMeta(metaCodec.encode(values));
    }

    @Test
    void get_listsEveryAttributeOfTheRoleWithItsSourceAndOptions() {
        when(productRepository.findById(shirt.getId())).thenReturn(Optional.of(shirt));

        AdminWearProfileResponse response = service.get(shirt.getId());

        assertThat(response.garmentRole()).isEqualTo(GarmentRole.TOP);
        assertThat(response.profiledAt()).isEqualTo(PROFILED);
        assertThat(response.facts()).extracting(WearFactResponse::attribute)
                .doesNotContain(WearAttribute.GARMENT_LENGTH)
                .contains(WearAttribute.WARMTH, WearAttribute.LAYER_TYPE);
        WearFactResponse formality = fact(response, WearAttribute.FORMALITY_LEVEL);
        assertThat(formality.value()).isEqualTo("CASUAL");
        assertThat(formality.source()).isEqualTo(WearSource.JUDGE);
        assertThat(formality.confidence()).isEqualTo(0.62);
        assertThat(fact(response, WearAttribute.LAYER_TYPE).options())
                .containsExactly("UNDERLAYER", "COLLARED", "BULKY");
        assertThat(fact(response, WearAttribute.PATTERN_LEVEL).value()).isNull();
    }

    @Test
    void get_unknownProduct_is404() {
        UUID unknown = UUID.randomUUID();
        when(productRepository.findById(unknown)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.get(unknown)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void update_changesOnlyTheSentFactsMarksThemManualAndLogsTheEdit() {
        when(productRepository.findForUpdate(shirt.getId())).thenReturn(Optional.of(shirt));

        AdminWearProfileResponse response = service.update(shirt.getId(),
                Map.of(WearAttribute.FORMALITY_LEVEL, "SMART"), adminId);

        assertThat(shirt.getFormalityLevel()).isEqualTo(FormalityLevel.SMART);
        assertThat(shirt.getWarmth()).isEqualTo(Warmth.LIGHT);
        assertThat(shirt.getWearProfiledAt()).isEqualTo(PROFILED);
        Map<WearAttribute, WearValue> stored = metaCodec.currentValues(shirt);
        assertThat(stored.get(WearAttribute.FORMALITY_LEVEL)).isEqualTo(WearValue.manual(FormalityLevel.SMART));
        assertThat(stored.get(WearAttribute.WARMTH)).isEqualTo(WearValue.rule(Warmth.LIGHT));
        assertThat(fact(response, WearAttribute.FORMALITY_LEVEL).source()).isEqualTo(WearSource.MANUAL);
        verify(securityEventLogger).wearProfileEdited(adminId, shirt.getId(), "formalityLevel=CASUAL->SMART");
    }

    @Test
    void update_aValueOutsideTheOptions_orAnAttributeOfAnotherRole_isRejectedWithoutChangingAnything() {
        when(productRepository.findForUpdate(shirt.getId())).thenReturn(Optional.of(shirt));
        String metaBefore = shirt.getWearProfileMeta();

        assertThatThrownBy(() -> service.update(shirt.getId(), Map.of(WearAttribute.LAYER_TYPE, "COAT",
                WearAttribute.GARMENT_LENGTH, "LONG", WearAttribute.WARMTH, "HEAVY"), adminId))
                .isInstanceOfSatisfying(FieldValidationException.class, exception ->
                        assertThat(exception.getFieldErrors()).containsOnlyKeys("facts.LAYER_TYPE",
                                "facts.GARMENT_LENGTH"));
        assertThat(shirt.getWarmth()).isEqualTo(Warmth.LIGHT);
        assertThat(shirt.getWearProfileMeta()).isEqualTo(metaBefore);
        verifyNoInteractions(securityEventLogger);
    }

    @Test
    void update_unknownProduct_is404() {
        UUID unknown = UUID.randomUUID();
        when(productRepository.findForUpdate(unknown)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.update(unknown, Map.of(WearAttribute.WARMTH, "HEAVY"), adminId))
                .isInstanceOf(ResourceNotFoundException.class);
        verify(productRepository, never()).save(any());
    }

    private static WearFactResponse fact(AdminWearProfileResponse response, WearAttribute attribute) {
        return response.facts().stream().filter(fact -> fact.attribute() == attribute).findFirst().orElseThrow();
    }
}
