package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.enums.FieldChangeSource;
import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collection;
import java.util.EnumSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

@Service
@AllArgsConstructor
public class ProductAttributeEditor {

    private static final Set<CatalogField> WEAR_PROFILE_INPUTS = EnumSet.of(CatalogField.ARTICLE_TYPE,
            CatalogField.USAGE, CatalogField.GARMENT_ROLE);

    private final ProductRepository productRepository;
    private final GarmentRoleResolver garmentRoleResolver;
    private final AuditAttributePins pins;

    public List<FieldChange> apply(Product product, Map<AuditAttribute, String> changes,
                                   Map<AuditAttribute, String> suggested) {
        List<FieldChange> applied = new ArrayList<>();
        for (AuditAttribute attribute : AuditAttribute.values()) {
            String value = changes.get(attribute);
            if (value != null) {
                change(product, attribute.field(), value, source(value, suggested.get(attribute)), applied);
            }
        }
        String articleType = changes.get(AuditAttribute.ARTICLE_TYPE);
        if (articleType != null && applied.stream().anyMatch(change -> change.field() == CatalogField.ARTICLE_TYPE)) {
            followArticleType(product, articleType,
                    source(articleType, suggested.get(AuditAttribute.ARTICLE_TYPE)), applied);
        }
        invalidateWearProfile(product, fieldsOf(applied));
        return List.copyOf(applied);
    }

    public void restore(Product product, Collection<FieldChange> changes) {
        Set<CatalogField> changed = EnumSet.noneOf(CatalogField.class);
        for (FieldChange change : changes) {
            if (!Objects.equals(change.field().read(product), change.before())) {
                changed.add(change.field());
            }
            change.field().write(product, change.before());
        }
        List<FieldChange> pinned = new ArrayList<>();
        applyPins(product, null, pinned);
        changed.addAll(fieldsOf(pinned));
        invalidateWearProfile(product, changed);
    }

    public List<FieldChange> enforcePins(Product product) {
        List<FieldChange> applied = new ArrayList<>();
        applyPins(product, null, applied);
        invalidateWearProfile(product, fieldsOf(applied));
        return List.copyOf(applied);
    }

    public static ProductChangeKind changeKind(Collection<FieldChange> changes) {
        return changes.stream().anyMatch(change -> change.field() == CatalogField.GARMENT_ROLE)
                ? ProductChangeKind.ROLE_CHANGED
                : ProductChangeKind.ATTRIBUTES_CHANGED;
    }

    private void followArticleType(Product product, String articleType, FieldChangeSource source,
                                   List<FieldChange> applied) {
        productRepository.findCategoryPairings(articleType, Limit.of(1)).stream().findFirst().ifPresent(pairing -> {
            change(product, CatalogField.MASTER_CATEGORY, pairing.getMasterCategory(), source, applied);
            change(product, CatalogField.SUB_CATEGORY, pairing.getSubCategory(), source, applied);
        });
        GarmentRole role = garmentRoleResolver.resolve(articleType).orElse(null);
        change(product, CatalogField.GARMENT_ROLE, role != null ? role.name() : null, source, applied);
        applyPins(product, source, applied);
    }

    private void applyPins(Product product, @Nullable FieldChangeSource source, List<FieldChange> applied) {
        pins.pins(product.getArticleType())
                .forEach((attribute, value) -> change(product, attribute.field(), value, source, applied));
    }

    private void invalidateWearProfile(Product product, Set<CatalogField> changed) {
        if (changed.stream().noneMatch(WEAR_PROFILE_INPUTS::contains)) {
            return;
        }
        product.setWearProfiledAt(null);
        if (changed.contains(CatalogField.GARMENT_ROLE)) {
            product.setLayerType(null);
            product.setGarmentLength(null);
        }
    }

    private static Set<CatalogField> fieldsOf(Collection<FieldChange> changes) {
        Set<CatalogField> fields = EnumSet.noneOf(CatalogField.class);
        changes.forEach(change -> fields.add(change.field()));
        return fields;
    }

    private static FieldChangeSource source(String value, @Nullable String suggested) {
        return value.equals(suggested) ? FieldChangeSource.SUGGESTED : FieldChangeSource.MANUAL;
    }

    private void change(Product product, CatalogField field, @Nullable String value,
                        @Nullable FieldChangeSource source, List<FieldChange> applied) {
        String before = field.read(product);
        if (Objects.equals(before, value)) {
            return;
        }
        field.write(product, value);
        applied.add(new FieldChange(field, before, value, source));
    }
}
