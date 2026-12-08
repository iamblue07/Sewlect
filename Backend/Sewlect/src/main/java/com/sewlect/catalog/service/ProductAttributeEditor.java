package com.sewlect.catalog.service;

import com.sewlect.catalog.enums.ProductChangeKind;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.enums.FieldChangeSource;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.support.GarmentRoleResolver;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Objects;

@Service
@AllArgsConstructor
public class ProductAttributeEditor {

    private final ProductRepository productRepository;
    private final GarmentRoleResolver garmentRoleResolver;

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
        return List.copyOf(applied);
    }

    public void restore(Product product, Collection<FieldChange> changes) {
        changes.forEach(change -> change.field().write(product, change.before()));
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
    }

    private static FieldChangeSource source(String value, @Nullable String suggested) {
        return value.equals(suggested) ? FieldChangeSource.SUGGESTED : FieldChangeSource.MANUAL;
    }

    private void change(Product product, CatalogField field, @Nullable String value, FieldChangeSource source,
                        List<FieldChange> applied) {
        String before = field.read(product);
        if (Objects.equals(before, value)) {
            return;
        }
        field.write(product, value);
        applied.add(new FieldChange(field, before, value, source));
    }
}
