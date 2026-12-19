package com.sewlect.catalog.repository;

import com.sewlect.catalog.domain.SlotQuery;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, ProductSlotQueryRepository.class})
class ProductSlotQueryRepositoryTest extends AbstractPostgresIntegrationTest {

    private static final Set<String> MEN_AND_UNISEX = Set.of("Men", "Unisex");
    private static final BigDecimal CEILING = new BigDecimal("100.00");
    private static final LocalDateTime EARLIER = LocalDateTime.of(2026, 12, 5, 10, 0);

    @Autowired
    private ProductSlotQueryRepository slotQueryRepository;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private EntityManager entityManager;

    @Test
    void findCandidates_returnsOnlyReadyPiecesOfTheSlotInTheAudienceNearestFirst() {
        Product nearest = persist(embedding(1f, 0f), product -> { });
        Product middle = persist(embedding(1f, 0.5f), product -> product.setGender("Unisex"));
        Product farthest = persist(embedding(1f, 2f), product -> product.setBasePrice(CEILING));
        persist(embedding(1f, 0f), product -> product.setGarmentRole(GarmentRole.BOTTOM));
        persist(embedding(1f, 0f), product -> product.setGender("Women"));
        persist(embedding(1f, 0f), product -> product.setBasePrice(new BigDecimal("100.01")));
        persist(embedding(1f, 0f), product -> product.setRetiredAt(EARLIER));
        persist(embedding(1f, 0f), product -> product.setAuditedAt(null));
        persist(embedding(1f, 0f), product -> product.setWearProfiledAt(null));
        persist(embedding(1f, 0f), product -> product.setPrimaryColor(null));
        persist(embedding(1f, 0f), product -> product.setDescription(null));
        persist(null, product -> { });
        Product openRetire = persist(embedding(1f, 0f), product -> { });
        entityManager.createNativeQuery("UPDATE products SET open_retire = true WHERE id = :id")
                .setParameter("id", openRetire.getId())
                .executeUpdate();
        flushAndClear();

        assertThat(slotQueryRepository.findCandidates(query(Map.of(), null, Set.of(), 10)))
                .extracting(Product::getId)
                .containsExactly(nearest.getId(), middle.getId(), farthest.getId());
    }

    @Test
    void findCandidates_appliesEveryWearFilterAsAnAllowedSet() {
        Product light = persist(embedding(1f, 0f), product -> { });
        Product medium = persist(embedding(1f, 0.1f), product -> product.setWarmth(Warmth.MEDIUM));
        persist(embedding(1f, 0f), product -> product.setWarmth(Warmth.HEAVY));
        persist(embedding(1f, 0f), product -> product.setWarmth(null));
        persist(embedding(1f, 0f), product -> product.setFormalityLevel(FormalityLevel.FORMAL));
        persist(embedding(1f, 0f), product -> product.setPatternLevel(PatternLevel.BOLD));
        flushAndClear();

        Map<WearAttribute, Set<String>> filters = Map.of(
                WearAttribute.WARMTH, Set.of("LIGHT", "MEDIUM"),
                WearAttribute.FORMALITY_LEVEL, Set.of("CASUAL", "SMART"),
                WearAttribute.PATTERN_LEVEL, Set.of("PLAIN", "SUBTLE"));

        assertThat(slotQueryRepository.findCandidates(query(filters, null, Set.of(), 10)))
                .extracting(Product::getId)
                .containsExactly(light.getId(), medium.getId());
    }

    @Test
    void findCandidates_keepsTheArticleTypeAndLeavesOutTheExcludedIds() {
        Product current = persist(embedding(1f, 0f), product -> product.setArticleType("Shirts"));
        Product other = persist(embedding(1f, 0.2f), product -> product.setArticleType("Shirts"));
        persist(embedding(1f, 0f), product -> product.setArticleType("Tshirts"));
        flushAndClear();

        assertThat(slotQueryRepository.findCandidates(query(Map.of(), "Shirts", Set.of(current.getId()), 10)))
                .extracting(Product::getId)
                .containsExactly(other.getId());
    }

    @Test
    void findCandidates_theLimitKeepsTheClosest() {
        Product nearest = persist(embedding(1f, 0f), product -> { });
        Product middle = persist(embedding(1f, 0.5f), product -> { });
        persist(embedding(1f, 2f), product -> { });
        flushAndClear();

        assertThat(slotQueryRepository.findCandidates(query(Map.of(), null, Set.of(), 2)))
                .extracting(Product::getId)
                .containsExactly(nearest.getId(), middle.getId());
    }

    @Test
    void findCandidates_noGendersOrNoRoom_returnsNothingWithoutAQuery() {
        persist(embedding(1f, 0f), product -> { });
        flushAndClear();

        SlotQuery noGenders = new SlotQuery(GarmentRole.TOP, Set.of(), CEILING, Map.of(), null, embedding(1f, 0f),
                Set.of(), 10);

        assertThat(slotQueryRepository.findCandidates(noGenders)).isEmpty();
        assertThat(slotQueryRepository.findCandidates(query(Map.of(), null, Set.of(), 0))).isEmpty();
    }

    private static SlotQuery query(Map<WearAttribute, Set<String>> filters, @Nullable String articleType,
                                   Set<UUID> excluded, int limit) {
        return new SlotQuery(GarmentRole.TOP, MEN_AND_UNISEX, CEILING, filters, articleType, embedding(1f, 0f),
                excluded, limit);
    }

    private Product persist(float @Nullable [] embedding, Consumer<Product> customise) {
        Product product = Product.builder()
                .externalId(UUID.randomUUID().toString())
                .articleType("Tshirts")
                .garmentRole(GarmentRole.TOP)
                .gender("Men")
                .basePrice(new BigDecimal("50.00"))
                .primaryColor("black")
                .description("A tee")
                .textEmbedding(embedding)
                .auditedAt(EARLIER)
                .wearProfiledAt(EARLIER)
                .warmth(Warmth.LIGHT)
                .formalityLevel(FormalityLevel.CASUAL)
                .patternLevel(PatternLevel.PLAIN)
                .build();
        customise.accept(product);
        return productRepository.saveAndFlush(product);
    }

    private void flushAndClear() {
        entityManager.flush();
        entityManager.clear();
    }

    static float[] embedding(float first, float second) {
        float[] embedding = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        embedding[0] = first;
        embedding[1] = second;
        return embedding;
    }
}
