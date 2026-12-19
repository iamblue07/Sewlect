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
import org.hibernate.Session;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, ProductSlotQueryRepository.class})
class ProductSlotQueryPlanTest extends AbstractPostgresIntegrationTest {

    private static final int CATALOG_SIZE = 5_000;
    private static final int LIMIT = 15;
    private static final Path PLAN_FILE = Path.of("target", "slot-query-explain.txt");

    @Autowired
    private ProductSlotQueryRepository slotQueryRepository;

    @Autowired
    private EntityManager entityManager;

    @Test
    void aTightlyConstrainedSlotQuery_fillsTheLimit_andOnTheHnswIndexStillFillsItThroughIterativeScan()
            throws IOException {
        seedCatalog();
        SlotQuery query = new SlotQuery(GarmentRole.TOP, Set.of("Men", "Unisex"), new BigDecimal("40.00"),
                Map.of(WearAttribute.WARMTH, Set.of("LIGHT", "MEDIUM"),
                        WearAttribute.FORMALITY_LEVEL, Set.of("CASUAL", "SMART"),
                        WearAttribute.PATTERN_LEVEL, Set.of("PLAIN", "SUBTLE")),
                null, reference(), Set.of(UUID.randomUUID(), UUID.randomUUID()), LIMIT);

        String plannersChoice = explain(query);
        List<Product> chosenByPlanner = slotQueryRepository.findCandidates(query);
        entityManager.createNativeQuery("SET LOCAL enable_seqscan = off").executeUpdate();
        entityManager.createNativeQuery("SET LOCAL enable_bitmapscan = off").executeUpdate();
        entityManager.createNativeQuery("SET LOCAL enable_sort = off").executeUpdate();
        String onTheHnswIndex = explain(query);
        List<Product> fromTheHnswIndex = slotQueryRepository.findCandidates(query);
        Files.createDirectories(PLAN_FILE.getParent());
        Files.writeString(PLAN_FILE, "-- planner's choice" + System.lineSeparator() + plannersChoice
                + System.lineSeparator() + System.lineSeparator() + "-- on the HNSW index" + System.lineSeparator()
                + onTheHnswIndex);

        assertThat(chosenByPlanner).hasSize(LIMIT).allSatisfy(ProductSlotQueryPlanTest::matchesTheConstraints);
        assertThat(onTheHnswIndex).contains(ProductEmbeddingColumnRepository.LIVE_INDEX);
        assertThat(fromTheHnswIndex).hasSize(LIMIT).allSatisfy(ProductSlotQueryPlanTest::matchesTheConstraints);
        assertThat(matchingRows()).isGreaterThan(LIMIT).isLessThan(CATALOG_SIZE / 20);
    }

    private String explain(SlotQuery query) {
        List<String> plan = ProductSlotQueryRepository.bind(entityManager.unwrap(Session.class)
                .createNativeQuery("EXPLAIN (ANALYZE, BUFFERS) " + ProductSlotQueryRepository.sql(query),
                        String.class), query).getResultList();
        return String.join(System.lineSeparator(), plan).replaceAll("'\\[[^']*]'", "'[reference]'");
    }

    private static void matchesTheConstraints(Product product) {
        assertThat(product.getGarmentRole()).isEqualTo(GarmentRole.TOP);
        assertThat(product.getGender()).isIn("Men", "Unisex");
        assertThat(product.getBasePrice()).isLessThanOrEqualTo(new BigDecimal("40.00"));
        assertThat(product.getWarmth()).isIn(Warmth.LIGHT, Warmth.MEDIUM);
        assertThat(product.getFormalityLevel()).isIn(FormalityLevel.CASUAL, FormalityLevel.SMART);
        assertThat(product.getPatternLevel()).isIn(PatternLevel.PLAIN, PatternLevel.SUBTLE);
    }

    private long matchingRows() {
        return ((Number) entityManager.createNativeQuery("""
                SELECT count(*) FROM products
                WHERE garment_role = 'TOP' AND gender IN ('Men', 'Unisex') AND base_price <= 40
                  AND warmth IN ('LIGHT', 'MEDIUM') AND formality_level IN ('CASUAL', 'SMART')
                  AND pattern_level IN ('PLAIN', 'SUBTLE')
                """).getSingleResult()).longValue();
    }

    private void seedCatalog() {
        entityManager.createNativeQuery("SELECT setseed(0.17)").getSingleResult();
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, article_type, garment_role, gender, base_price,
                            primary_color, description, text_embedding, audited_at, wear_profiled_at, warmth,
                            formality_level, pattern_level, tradition, created_at)
                        SELECT gen_random_uuid(), 'plan-' || i, 'Tshirts',
                               (ARRAY['TOP', 'BOTTOM', 'FOOTWEAR', 'FULL_BODY'])[1 + floor(random() * 4)::int],
                               (ARRAY['Men', 'Women', 'Unisex'])[1 + floor(random() * 3)::int],
                               5 + floor(random() * 95), 'black', 'seeded piece',
                               (SELECT CAST(array_agg(random() - 0.5) AS vector)
                                FROM generate_series(1, :dimensions) WHERE i > 0),
                               now(), now(),
                               (ARRAY['LIGHT', 'MEDIUM', 'HEAVY'])[1 + floor(random() * 3)::int],
                               (ARRAY['ACTIVE', 'CASUAL', 'SMART', 'FORMAL'])[1 + floor(random() * 4)::int],
                               (ARRAY['PLAIN', 'SUBTLE', 'BOLD'])[1 + floor(random() * 3)::int],
                               'WESTERN', now()
                        FROM generate_series(1, :size) i
                        """)
                .setParameter("dimensions", Product.TEXT_EMBEDDING_DIMENSIONS)
                .setParameter("size", CATALOG_SIZE)
                .executeUpdate();
        entityManager.createNativeQuery("ANALYZE products").executeUpdate();
    }

    private static float[] reference() {
        float[] reference = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        for (int i = 0; i < reference.length; i++) {
            reference[i] = (i % 2 == 0 ? 1f : -1f) / (float) Math.sqrt(reference.length);
        }
        return reference;
    }
}
