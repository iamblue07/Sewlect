package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.EmbeddingShadowStatus;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.repository.ProductEmbeddingColumnRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.ai.domain.EmbeddingShadow;
import com.sewlect.common.ai.properties.DeepInfraProperties;
import com.sewlect.common.ai.service.AiModelSelection;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.common.persistence.support.ConnectionPoolRefresher;
import com.sewlect.common.persistence.support.VectorLiteralFormatter;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import com.sewlect.support.DeepInfraTestProperties;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import javax.sql.DataSource;
import java.math.BigDecimal;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

@DataJpaTest(properties = {
        "common.ai.models.chat=openai/gpt-oss-120b",
        "common.ai.models.classifier=nace-ai/drex-max-v2",
        "common.ai.models.classifier-default=nace-ai/drex-max-v2",
        "common.ai.models.embedding=Qwen/Qwen3-Embedding-4B,Qwen/Qwen3-Embedding-8B"
})
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@Import({JpaAuditingConfig.class, EmbeddingSwapService.class, ProductEmbeddingColumnRepository.class,
        AiModelSelection.class, ConnectionPoolRefresher.class, EmbeddingSwapIntegrationTest.Beans.class})
class EmbeddingSwapIntegrationTest extends AbstractPostgresIntegrationTest {

    private static final String OLD_MODEL = "Qwen/Qwen3-Embedding-4B";
    private static final String NEW_MODEL = "Qwen/Qwen3-Embedding-8B";

    @TestConfiguration
    static class Beans {

        @Bean
        Clock clock() {
            return Clock.systemUTC();
        }

        @Bean
        JdbcTemplate jdbcTemplate(DataSource dataSource) {
            return new JdbcTemplate(dataSource);
        }

        @Bean
        DeepInfraProperties deepInfraProperties() {
            return DeepInfraTestProperties.of("key", OLD_MODEL, "openai/gpt-oss-120b");
        }
    }

    @MockitoBean
    private AdminJobService adminJobService;

    @MockitoBean
    private SecurityEventLogger securityEventLogger;

    @Autowired
    private EmbeddingSwapService swapService;

    @Autowired
    private ProductEmbeddingColumnRepository columns;

    @Autowired
    private ProductRepository productRepository;

    @Autowired
    private AiModelSelection aiModelSelection;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private final UUID adminId = UUID.randomUUID();
    private Product first;
    private Product second;

    @BeforeEach
    void setUp() {
        when(adminJobService.findActive(CatalogEmbeddingService.EMBEDDINGS_JOB_GROUP)).thenReturn(Optional.empty());
        first = productRepository.save(product(vector(1f, 0f)));
        second = productRepository.save(product(vector(0f, 1f)));
        jdbcTemplate.update("INSERT INTO users (id, email, password_hash, role, created_at) VALUES (?, ?, ?, ?, now())",
                adminId, adminId + "@sewlect.test", "hash", "ADMIN");
        aiModelSelection.refresh();
    }

    @AfterEach
    void tearDown() {
        jdbcTemplate.execute("DELETE FROM ai_model_settings");
        jdbcTemplate.update("DELETE FROM users WHERE id = ?", adminId);
        productRepository.deleteAllById(List.of(first.getId(), second.getId()));
        columns.resetShadow();
        aiModelSelection.refresh();
    }

    @Test
    void activate_withoutAShadow_isRefused() {
        assertThatThrownBy(() -> swapService.activate(adminId)).isInstanceOf(ConflictException.class);
    }

    @Test
    void activate_whileTheShadowIsIncompleteOrUnindexed_isRefused() {
        aiModelSelection.setEmbeddingShadow(NEW_MODEL, adminId);
        columns.write(EmbeddingTarget.SHADOW, Map.of(first.getId(), vector(0f, 1f)));

        assertThatThrownBy(() -> swapService.activate(adminId))
                .isInstanceOf(ConflictException.class).hasMessageContaining("incomplete");

        columns.write(EmbeddingTarget.SHADOW, Map.of(second.getId(), vector(1f, 0f)));

        assertThatThrownBy(() -> swapService.activate(adminId))
                .isInstanceOf(ConflictException.class).hasMessageContaining("index");
    }

    @Test
    void activateRollbackAndDiscard_swapColumnsIndexesAndModelsWhileQueriesKeepWorking() {
        aiModelSelection.setEmbeddingShadow(NEW_MODEL, adminId);
        columns.write(EmbeddingTarget.SHADOW, Map.of(first.getId(), vector(0f, 1f), second.getId(), vector(1f, 0f)));
        columns.buildShadowIndex();
        EmbeddingShadowStatus ready = swapService.shadowStatus();
        assertThat(ready.complete()).isTrue();

        swapService.activate(adminId);

        assertThat(aiModelSelection.embeddingModel()).isEqualTo(NEW_MODEL);
        assertThat(aiModelSelection.embeddingShadow()).contains(new EmbeddingShadow(OLD_MODEL, true));
        assertThat(nearestTo(vector(1f, 0f))).isEqualTo(second.getId());
        assertIndexesFollowTheirColumns();
        assertThatThrownBy(() -> swapService.activate(adminId)).isInstanceOf(ConflictException.class);

        swapService.rollback(adminId);

        assertThat(aiModelSelection.embeddingModel()).isEqualTo(OLD_MODEL);
        assertThat(nearestTo(vector(1f, 0f))).isEqualTo(first.getId());
        assertIndexesFollowTheirColumns();

        swapService.discard(adminId);

        assertThat(aiModelSelection.embeddingShadow()).isEmpty();
        assertThat(columns.countFilled(EmbeddingTarget.SHADOW)).isZero();
        assertThat(columns.isShadowIndexReady()).isFalse();
        assertThat(nearestTo(vector(1f, 0f))).isEqualTo(first.getId());
    }

    private UUID nearestTo(float[] reference) {
        return jdbcTemplate.queryForObject("SELECT p.id FROM products p WHERE p.garment_role = 'TOP' "
                        + "ORDER BY CAST(p.text_embedding AS " + ProductRepository.HALFVEC_TYPE + ")"
                        + " <=> CAST(? AS " + ProductRepository.HALFVEC_TYPE + ") LIMIT 1",
                UUID.class, VectorLiteralFormatter.format(reference));
    }

    private void assertIndexesFollowTheirColumns() {
        String live = jdbcTemplate.queryForObject("SELECT indexdef FROM pg_indexes WHERE indexname = ?", String.class,
                ProductEmbeddingColumnRepository.LIVE_INDEX);
        String shadow = jdbcTemplate.queryForObject("SELECT indexdef FROM pg_indexes WHERE indexname = ?", String.class,
                ProductEmbeddingColumnRepository.SHADOW_INDEX);
        assertThat(live).contains("(text_embedding)::halfvec");
        assertThat(shadow).contains("(text_embedding_next)::halfvec");
    }

    private Product product(float[] embedding) {
        return Product.builder()
                .externalId(UUID.randomUUID().toString())
                .garmentRole(GarmentRole.TOP)
                .gender("Men")
                .basePrice(new BigDecimal("50.00"))
                .primaryColor("black")
                .occasion("casual")
                .description("A top")
                .textEmbedding(embedding)
                .build();
    }

    private float[] vector(float first, float second) {
        float[] vector = new float[Product.TEXT_EMBEDDING_DIMENSIONS];
        vector[0] = first;
        vector[1] = second;
        return vector;
    }
}
