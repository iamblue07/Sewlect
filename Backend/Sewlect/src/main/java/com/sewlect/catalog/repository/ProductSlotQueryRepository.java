package com.sewlect.catalog.repository;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.support.CatalogSqlFragments;
import com.sewlect.common.persistence.support.VectorLiteralFormatter;
import jakarta.persistence.EntityManager;
import lombok.AllArgsConstructor;
import org.hibernate.Session;
import org.hibernate.query.NativeQuery;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Set;

@Repository
@AllArgsConstructor
public class ProductSlotQueryRepository {

    private final EntityManager entityManager;

    @Transactional(readOnly = true)
    public List<Product> findCandidates(SlotQuery slot) {
        if (slot.genders().isEmpty() || slot.limit() <= 0) {
            return List.of();
        }
        return bind(entityManager.unwrap(Session.class).createNativeQuery(sql(slot), Product.class), slot)
                .getResultList();
    }

    static <T> NativeQuery<T> bind(NativeQuery<T> query, SlotQuery slot) {
        query.setParameter("role", slot.role().name())
                .setParameterList("genders", slot.genders())
                .setParameter("priceCeiling", slot.priceCeiling())
                .setParameter("reference", VectorLiteralFormatter.format(slot.reference()))
                .setParameter("limit", slot.limit());
        for (Map.Entry<WearAttribute, Set<String>> filter : slot.wearFilters().entrySet()) {
            query.setParameterList(filter.getKey().key(), filter.getValue());
        }
        if (slot.articleType() != null) {
            query.setParameter("articleType", slot.articleType());
        }
        if (!slot.excludedIds().isEmpty()) {
            query.setParameterList("excludedIds", slot.excludedIds());
        }
        return query;
    }

    static String sql(SlotQuery slot) {
        StringBuilder sql = new StringBuilder("SELECT p.* FROM products p WHERE ")
                .append(CatalogSqlFragments.OUTFIT_READY)
                .append(" AND p.garment_role = :role AND p.gender IN (:genders) AND p.base_price <= :priceCeiling");
        for (WearAttribute attribute : WearAttribute.values()) {
            if (slot.wearFilters().containsKey(attribute)) {
                sql.append(" AND p.").append(attribute.column()).append(" IN (:").append(attribute.key()).append(')');
            }
        }
        if (slot.articleType() != null) {
            sql.append(" AND p.article_type = :articleType");
        }
        if (!slot.excludedIds().isEmpty()) {
            sql.append(" AND p.id NOT IN (:excludedIds)");
        }
        return sql.append(' ').append(ProductRepository.NEAREST_TO_REFERENCE).toString();
    }
}
