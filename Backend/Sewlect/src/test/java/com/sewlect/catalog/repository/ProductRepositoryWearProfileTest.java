package com.sewlect.catalog.repository;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.entity.Product;
import com.sewlect.common.persistence.support.DatabaseUuidOrder;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.catalog.enums.WearProfileMode;
import com.sewlect.catalog.service.WearProfilePersistenceService;
import com.sewlect.catalog.support.WearProfileMetaCodec;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceException;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.json.JsonMapper;

import java.time.LocalDateTime;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, WearProfilePersistenceService.class,
        WearProfileMetaCodec.class, ProductRepositoryWearProfileTest.Beans.class})
class ProductRepositoryWearProfileTest extends AbstractPostgresIntegrationTest {

    @TestConfiguration
    static class Beans {

        @Bean
        JsonMapper jsonMapper() {
            return JsonMapper.builder().build();
        }
    }

    private static final UUID FIRST = new UUID(0, 0);
    private static final LocalDateTime CUTOFF = LocalDateTime.of(2026, 12, 17, 10, 0);

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private WearProfilePersistenceService persistenceService;

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private WearProfileMetaCodec metaCodec;

    @Test
    void scope_newMode_leavesOutRetiredRoleLessDescriptionLessUnauditedOpenRetireAndProfiledProducts() {
        Product pending = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        persist("Tshirts", GarmentRole.TOP, "A tee", LocalDateTime.of(2026, 12, 1, 9, 0), null);
        persist("Socks", null, "Socks", null, null);
        persist("Tshirts", GarmentRole.TOP, null, null, null);
        Product unaudited = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        Product openRetire = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        Product profiledBefore = persist("Shirts", GarmentRole.TOP, "A shirt", null, CUTOFF.minusDays(1));
        Product profiledAfter = persist("Shirts", GarmentRole.TOP, "A shirt", null, CUTOFF.plusMinutes(1));
        Product profiledAtTheCutoff = persist("Shirts", GarmentRole.TOP, "A shirt", null, CUTOFF);
        execute("UPDATE products SET audited_at = NULL WHERE id = :id", unaudited.getId());
        execute("UPDATE products SET open_retire = true WHERE id = :id", openRetire.getId());
        flushAndClear();

        assertThat(productRepository.findWearProfilableAfter(FIRST, 100, WearProfileMode.NEW, CUTOFF))
                .extracting(Product::getId).containsExactly(pending.getId());
        assertThat(productRepository.countWearProfilable(WearProfileMode.NEW, CUTOFF)).isEqualTo(1);

        assertThat(productRepository.findWearProfilableAfter(FIRST, 100, WearProfileMode.RULES, CUTOFF))
                .extracting(Product::getId).containsExactly(profiledBefore.getId());
        assertThat(productRepository.countWearProfilable(WearProfileMode.RULES, CUTOFF)).isEqualTo(1);

        assertThat(productRepository.findWearProfilableAfter(FIRST, 100, WearProfileMode.ALL, CUTOFF))
                .extracting(Product::getId)
                .containsExactlyInAnyOrder(pending.getId(), profiledBefore.getId())
                .doesNotContain(profiledAfter.getId(), profiledAtTheCutoff.getId());
        assertThat(productRepository.countWearProfilable(WearProfileMode.ALL, CUTOFF)).isEqualTo(2);
    }

    @Test
    void findWearProfilableAfter_pagesByIdWithTheLimit() {
        Product a = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        Product b = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        Product c = persist("Tshirts", GarmentRole.TOP, "A tee", null, null);
        flushAndClear();
        List<UUID> sorted = Stream.of(a.getId(), b.getId(), c.getId()).sorted(DatabaseUuidOrder.COMPARATOR).toList();

        assertThat(productRepository.findWearProfilableAfter(FIRST, 2, WearProfileMode.NEW, CUTOFF))
                .extracting(Product::getId).containsExactly(sorted.get(0), sorted.get(1));
        assertThat(productRepository.findWearProfilableAfter(sorted.get(1), 2, WearProfileMode.NEW, CUTOFF))
                .extracting(Product::getId).containsExactly(sorted.get(2));
    }

    @Test
    void save_storesTheValuesTheMetaAndTheTime() {
        Product product = persist("Shirts", GarmentRole.TOP, "A linen shirt", null, null);
        flushAndClear();
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.put(WearAttribute.WARMTH, WearValue.keyword(Warmth.LIGHT));
        values.put(WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.SMART, 0.7));
        values.put(WearAttribute.TRADITION, WearValue.rule(Tradition.WESTERN));
        values.put(WearAttribute.PATTERN_LEVEL, WearValue.keyword(PatternLevel.PLAIN));
        values.put(WearAttribute.LAYER_TYPE, WearValue.rule(LayerType.COLLARED));

        assertThat(persistenceService.save(subject(product), values)).isTrue();
        flushAndClear();

        Product stored = productRepository.findById(product.getId()).orElseThrow();
        assertThat(stored.getWarmth()).isEqualTo(Warmth.LIGHT);
        assertThat(stored.getFormalityLevel()).isEqualTo(FormalityLevel.SMART);
        assertThat(stored.getTradition()).isEqualTo(Tradition.WESTERN);
        assertThat(stored.getPatternLevel()).isEqualTo(PatternLevel.PLAIN);
        assertThat(stored.getLayerType()).isEqualTo(LayerType.COLLARED);
        assertThat(stored.getGarmentLength()).isNull();
        assertThat(stored.getWearProfiledAt()).isNotNull();
        assertThat(stored.getWearProfileMeta()).contains("\"formalityLevel\"", "\"JUDGE\"", "0.7");
        assertThat(productRepository.countWearProfilable(WearProfileMode.NEW, LocalDateTime.now())).isZero();
    }

    @Test
    void save_keepsAManualValueAndItsMetaWhateverTheJobSends() {
        Product product = persist("Shirts", GarmentRole.TOP, "A shirt", null, null);
        entityManager.createNativeQuery("UPDATE products SET warmth = 'HEAVY', wear_profile_meta = CAST(:meta AS jsonb) "
                        + "WHERE id = :id")
                .setParameter("meta", "{\"warmth\": {\"source\": \"MANUAL\"}}")
                .setParameter("id", product.getId())
                .executeUpdate();
        flushAndClear();
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.put(WearAttribute.WARMTH, WearValue.keyword(Warmth.LIGHT));
        values.put(WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.SMART, 0.7));

        assertThat(persistenceService.save(subject(product), values)).isTrue();
        flushAndClear();

        Product stored = productRepository.findById(product.getId()).orElseThrow();
        assertThat(stored.getWarmth()).isEqualTo(Warmth.HEAVY);
        assertThat(stored.getFormalityLevel()).isEqualTo(FormalityLevel.SMART);
        assertThat(metaCodec.currentValues(stored))
                .containsEntry(WearAttribute.WARMTH, WearValue.manual(Warmth.HEAVY))
                .containsEntry(WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.SMART, 0.7));
    }

    @Test
    void save_aStaleManualMetaWithoutAValue_doesNotBlockTheNewValue() {
        Product product = persist("Shirts", GarmentRole.TOP, "A shirt", null, null);
        entityManager.createNativeQuery("UPDATE products SET wear_profile_meta = CAST(:meta AS jsonb) WHERE id = :id")
                .setParameter("meta", "{\"layerType\": {\"source\": \"MANUAL\"}}")
                .setParameter("id", product.getId())
                .executeUpdate();
        flushAndClear();

        assertThat(persistenceService.save(subject(product),
                Map.of(WearAttribute.LAYER_TYPE, WearValue.rule(LayerType.COLLARED)))).isTrue();
        flushAndClear();

        Product stored = productRepository.findById(product.getId()).orElseThrow();
        assertThat(metaCodec.currentValues(stored))
                .containsEntry(WearAttribute.LAYER_TYPE, WearValue.rule(LayerType.COLLARED));
    }

    @Test
    void save_aProductWhoseInputsChangedMeanwhile_writesNothing() {
        Product product = persist("Shirts", GarmentRole.TOP, "A shirt", null, null);
        flushAndClear();
        WearProfileSubject before = subject(product);
        entityManager.createNativeQuery("UPDATE products SET usage = 'Formal' WHERE id = :id")
                .setParameter("id", product.getId())
                .executeUpdate();

        assertThat(persistenceService.save(before, Map.of(WearAttribute.WARMTH, WearValue.keyword(Warmth.LIGHT))))
                .isFalse();
        flushAndClear();

        assertThat(productRepository.findById(product.getId()).orElseThrow().getWearProfiledAt()).isNull();
    }

    @Test
    void save_aNullUsageOnBothSides_stillMatches() {
        Product product = persist("Shirts", GarmentRole.TOP, "A shirt", null, null);
        entityManager.createNativeQuery("UPDATE products SET usage = NULL WHERE id = :id")
                .setParameter("id", product.getId())
                .executeUpdate();
        flushAndClear();

        assertThat(persistenceService.save(subject(productRepository.findById(product.getId()).orElseThrow()),
                Map.of(WearAttribute.WARMTH, WearValue.keyword(Warmth.LIGHT)))).isTrue();
    }

    @Test
    void theSchema_refusesALayerTypeThatDoesNotFitTheRole() {
        Product product = persist("Jeans", GarmentRole.BOTTOM, "Jeans", null, null);
        flushAndClear();

        assertThatThrownBy(() -> {
            entityManager.createNativeQuery("UPDATE products SET layer_type = 'COLLARED' WHERE id = :id")
                    .setParameter("id", product.getId())
                    .executeUpdate();
            entityManager.flush();
        }).isInstanceOf(PersistenceException.class);
    }

    @Test
    void theSchema_refusesALengthOnATop() {
        Product product = persist("Shirts", GarmentRole.TOP, "A shirt", null, null);
        flushAndClear();

        assertThatThrownBy(() -> {
            entityManager.createNativeQuery("UPDATE products SET garment_length = 'LONG' WHERE id = :id")
                    .setParameter("id", product.getId())
                    .executeUpdate();
            entityManager.flush();
        }).isInstanceOf(PersistenceException.class);
    }

    @Test
    void save_aLengthForABottom_isStored() {
        Product product = persist("Jeans", GarmentRole.BOTTOM, "Jeans", null, null);
        flushAndClear();

        assertThat(persistenceService.save(subject(product),
                Map.of(WearAttribute.GARMENT_LENGTH, WearValue.rule(GarmentLength.LONG)))).isTrue();
        flushAndClear();

        assertThat(productRepository.findById(product.getId()).orElseThrow().getGarmentLength())
                .isEqualTo(GarmentLength.LONG);
    }

    private static WearProfileSubject subject(Product product) {
        return WearProfileSubject.of(product, Map.of());
    }

    private Product persist(String articleType, @Nullable GarmentRole role, @Nullable String description,
                            @Nullable LocalDateTime retiredAt, @Nullable LocalDateTime profiledAt) {
        return productRepository.saveAndFlush(Product.builder().externalId(UUID.randomUUID().toString())
                .articleType(articleType).usage("Casual").garmentRole(role).description(description)
                .primaryColor("Black").textEmbedding(embedding()).auditedAt(CUTOFF.minusDays(2))
                .retiredAt(retiredAt).wearProfiledAt(profiledAt).build());
    }

    private void execute(String sql, UUID productId) {
        entityManager.createNativeQuery(sql).setParameter("id", productId).executeUpdate();
    }

    private static float[] embedding() {
        float[] embedding = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        embedding[0] = 1f;
        return embedding;
    }

    private void flushAndClear() {
        entityManager.flush();
        entityManager.clear();
    }
}
