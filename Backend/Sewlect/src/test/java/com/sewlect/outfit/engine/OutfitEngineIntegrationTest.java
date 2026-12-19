package com.sewlect.outfit.engine;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductSlotQueryRepository;
import com.sewlect.catalog.service.ProductSearchService;
import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.rules.OutfitRules;
import com.sewlect.outfit.service.OutfitCompatibilityScorer;
import com.sewlect.outfit.service.OutfitPersistenceService.PersistenceCandidate;
import com.sewlect.outfit.support.OutfitItemSetHasher;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.EngineCatalogSeed;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@Import({JpaAuditingConfig.class, CommonBeansConfig.class, ProductSlotQueryRepository.class, ProductSearchService.class,
        CompatibleSlotSearch.class, OutfitRules.class, OutfitCompatibilityScorer.class, OutfitItemSetHasher.class,
        OutfitAssemblyEngine.class})
class OutfitEngineIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final Set<String> ALL_GENDERS = Set.of("Men", "Women", "Unisex");
    private static final BigDecimal CEILING = new BigDecimal("400");

    @Autowired
    private OutfitAssemblyEngine engine;

    @Autowired
    private OutfitRules rules;

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private PlatformTransactionManager transactionManager;

    private TransactionTemplate transaction;
    private Set<UUID> ineligible;

    @BeforeEach
    void setUp() {
        transaction = new TransactionTemplate(transactionManager);
        transaction.executeWithoutResult(status -> EngineCatalogSeed.seed(entityManager, 40));
        ineligible = transaction.execute(status -> Set.of(
                ineligibleTop("wear_profiled_at = NULL"),
                ineligibleTop("audited_at = NULL"),
                ineligibleTop("open_retire = true"),
                ineligibleTop("retired_at = now()")));
    }

    @AfterEach
    void tearDown() {
        transaction.executeWithoutResult(status -> EngineCatalogSeed.clear(entityManager));
    }

    @Test
    void feed_onlyUsesReadyPiecesAndKeepsEveryRule() {
        List<PersistenceCandidate> outfits = engine.assemble(AssemblyRequest.forFeed(ALL_GENDERS, CEILING, 50,
                new FeedAssembly(UUID.randomUUID(), Set.of(), false, Set.of(), FeedHistory.NONE, List.of()))).outfits();

        assertThat(outfits).hasSizeGreaterThanOrEqualTo(30);
        assertThat(outfits).allSatisfy(candidate -> {
            assertThat(rules.passes(candidate.products(), Set.of())).isTrue();
            assertThat(candidate.products()).extracting(Product::getId).doesNotContainAnyElementsOf(ineligible);
        });
    }

    @Test
    void search_twoBlueprintsBothGetOutfitsFromReadyPiecesOnly() {
        Random random = new Random(8);
        List<List<PlannedSlot>> plans = List.of(
                List.of(slot(GarmentRole.TOP, random), slot(GarmentRole.BOTTOM, random),
                        slot(GarmentRole.FOOTWEAR, random)),
                List.of(slot(GarmentRole.FULL_BODY, random), slot(GarmentRole.FOOTWEAR, random)));

        List<PersistenceCandidate> outfits = engine.assemble(AssemblyRequest.forSearch(ALL_GENDERS, CEILING, 10,
                plans, Set.of())).outfits();

        assertThat(outfits).anySatisfy(candidate -> assertThat(candidate.products())
                .anyMatch(piece -> piece.getGarmentRole() == GarmentRole.FULL_BODY));
        assertThat(outfits).anySatisfy(candidate -> assertThat(candidate.products())
                .anyMatch(piece -> piece.getGarmentRole() == GarmentRole.TOP));
        assertThat(outfits).allSatisfy(candidate -> assertThat(candidate.products()).extracting(Product::getId)
                .doesNotContainAnyElementsOf(ineligible));
    }

    private UUID ineligibleTop(String defect) {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO products (id, external_id, article_type, garment_role, gender, base_price,
                            primary_color, description, text_embedding, audited_at, wear_profiled_at, warmth,
                            formality_level, pattern_level, tradition, layer_type, created_at)
                        SELECT :id, :externalId, 'Shirts', 'TOP', 'Unisex', 10, 'Black', 'not ready',
                               text_embedding, now(), now(), 'MEDIUM', 'CASUAL', 'PLAIN', 'WESTERN', 'COLLARED', now()
                        FROM products WHERE garment_role = 'TOP' AND external_id LIKE :prefix LIMIT 1
                        """)
                .setParameter("id", id)
                .setParameter("externalId", EngineCatalogSeed.EXTERNAL_ID_PREFIX + "x-" + id)
                .setParameter("prefix", EngineCatalogSeed.EXTERNAL_ID_PREFIX + "%")
                .executeUpdate();
        entityManager.createNativeQuery("UPDATE products SET " + defect + " WHERE id = :id")
                .setParameter("id", id)
                .executeUpdate();
        return id;
    }

    private static PlannedSlot slot(GarmentRole role, Random random) {
        float[] vector = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        double length = 0;
        for (int i = 0; i < vector.length; i++) {
            vector[i] = (float) random.nextGaussian();
            length += vector[i] * vector[i];
        }
        for (int i = 0; i < vector.length; i++) {
            vector[i] = (float) (vector[i] / Math.sqrt(length));
        }
        return new PlannedSlot(role, vector);
    }
}
