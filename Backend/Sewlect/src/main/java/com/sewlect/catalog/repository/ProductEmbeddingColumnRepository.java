package com.sewlect.catalog.repository;

import com.sewlect.catalog.domain.ProductDescription;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.EmbeddingTarget;
import com.sewlect.catalog.properties.CatalogHnswProperties;
import com.sewlect.common.persistence.support.VectorLiteralFormatter;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
@AllArgsConstructor
@EnableConfigurationProperties(CatalogHnswProperties.class)
public class ProductEmbeddingColumnRepository {

    public static final UUID FIRST_ID = new UUID(0L, 0L);
    public static final String LIVE_INDEX = "idx_products_text_embedding_hnsw";
    public static final String SHADOW_INDEX = "idx_products_text_embedding_next_hnsw";

    private static final String VECTOR_TYPE = "vector(" + Product.TEXT_EMBEDDING_DIMENSIONS + ")";
    private static final String HALFVEC_TYPE = "halfvec(" + Product.TEXT_EMBEDDING_DIMENSIONS + ")";
    private static final String SWAP_COLUMN = "text_embedding_swap";
    private static final String SWAP_INDEX = "idx_products_text_embedding_swap_hnsw";
    private static final RowMapper<ProductDescription> DESCRIPTION_ROW = (rs, rowNum) ->
            new ProductDescription(rs.getObject("id", UUID.class), rs.getString("description"));

    private final JdbcTemplate jdbcTemplate;
    private final CatalogHnswProperties hnsw;

    public List<ProductDescription> findMissingAfter(EmbeddingTarget target, UUID after, int limit) {
        return jdbcTemplate.query("SELECT id, description FROM products WHERE description IS NOT NULL AND "
                + target.column() + " IS NULL AND id > ? ORDER BY id LIMIT ?", DESCRIPTION_ROW, after, limit);
    }

    public List<ProductDescription> findDescribedAfter(UUID after, int limit) {
        return jdbcTemplate.query("SELECT id, description FROM products WHERE description IS NOT NULL AND id > ? "
                + "ORDER BY id LIMIT ?", DESCRIPTION_ROW, after, limit);
    }

    public long countMissing(EmbeddingTarget target) {
        Long count = jdbcTemplate.queryForObject("SELECT count(*) FROM products WHERE description IS NOT NULL AND "
                + target.column() + " IS NULL", Long.class);
        return count != null ? count : 0L;
    }

    public long countFilled(EmbeddingTarget target) {
        Long count = jdbcTemplate.queryForObject("SELECT count(*) FROM products WHERE description IS NOT NULL AND "
                + target.column() + " IS NOT NULL", Long.class);
        return count != null ? count : 0L;
    }

    public void write(EmbeddingTarget target, Map<UUID, float[]> embeddings) {
        List<Object[]> rows = new ArrayList<>(embeddings.size());
        embeddings.forEach((id, vector) -> rows.add(new Object[]{VectorLiteralFormatter.format(vector), id}));
        jdbcTemplate.batchUpdate("UPDATE products SET " + target.column() + " = CAST(? AS " + VECTOR_TYPE
                + ") WHERE id = ?", rows);
    }

    public boolean isShadowIndexReady() {
        Boolean valid = jdbcTemplate.query("""
                SELECT i.indisvalid FROM pg_index i
                JOIN pg_class c ON c.oid = i.indexrelid
                WHERE c.relname = ?
                """, rs -> rs.next() ? rs.getBoolean(1) : Boolean.FALSE, SHADOW_INDEX);
        return Boolean.TRUE.equals(valid);
    }

    public void buildShadowIndex() {
        jdbcTemplate.execute("DROP INDEX CONCURRENTLY IF EXISTS " + SHADOW_INDEX);
        jdbcTemplate.execute("CREATE INDEX CONCURRENTLY " + SHADOW_INDEX + " ON products USING hnsw (("
                + EmbeddingTarget.SHADOW.column() + "::" + HALFVEC_TYPE + ") halfvec_cosine_ops)"
                + " WITH (m = " + hnsw.m() + ", ef_construction = " + hnsw.efConstruction() + ")");
    }

    public void resetShadow() {
        jdbcTemplate.execute("DROP INDEX IF EXISTS " + SHADOW_INDEX);
        jdbcTemplate.execute("ALTER TABLE products DROP COLUMN " + EmbeddingTarget.SHADOW.column());
        jdbcTemplate.execute("ALTER TABLE products ADD COLUMN " + EmbeddingTarget.SHADOW.column() + " " + VECTOR_TYPE);
    }

    public void swapLiveAndShadow() {
        String live = EmbeddingTarget.LIVE.column();
        String shadow = EmbeddingTarget.SHADOW.column();
        jdbcTemplate.execute("ALTER TABLE products RENAME COLUMN " + live + " TO " + SWAP_COLUMN);
        jdbcTemplate.execute("ALTER TABLE products RENAME COLUMN " + shadow + " TO " + live);
        jdbcTemplate.execute("ALTER TABLE products RENAME COLUMN " + SWAP_COLUMN + " TO " + shadow);
        jdbcTemplate.execute("ALTER INDEX IF EXISTS " + LIVE_INDEX + " RENAME TO " + SWAP_INDEX);
        jdbcTemplate.execute("ALTER INDEX IF EXISTS " + SHADOW_INDEX + " RENAME TO " + LIVE_INDEX);
        jdbcTemplate.execute("ALTER INDEX IF EXISTS " + SWAP_INDEX + " RENAME TO " + SHADOW_INDEX);
    }
}
