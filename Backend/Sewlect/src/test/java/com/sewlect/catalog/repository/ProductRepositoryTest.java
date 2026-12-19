package com.sewlect.catalog.repository;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.math.BigDecimal;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class})
class ProductRepositoryTest extends AbstractPostgresIntegrationTest {

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private EntityManager entityManager;

    @Test
    void findDistinctOccasions_returnsEachNonNullOccasionOnceInAlphabeticalOrder() {
        persist(GarmentRole.TOP, "Men", "work");
        persist(GarmentRole.TOP, "Men", "casual");
        persist(GarmentRole.BOTTOM, "Women", "casual");
        persist(GarmentRole.TOP, "Men", null);
        entityManager.flush();
        entityManager.clear();

        assertThat(productRepository.findDistinctOccasions()).containsExactly("casual", "work");
    }

    private void persist(GarmentRole role, String gender, String occasion) {
        float[] embedding = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        embedding[0] = 1f;
        productRepository.save(Product.builder()
                .externalId(UUID.randomUUID().toString())
                .garmentRole(role)
                .gender(gender)
                .basePrice(new BigDecimal("50.00"))
                .occasion(occasion)
                .primaryColor("black")
                .textEmbedding(embedding)
                .build());
    }
}
