package com.sewlect.catalog.support;

public final class CatalogSqlFragments {

    public static final String OUTFIT_ELIGIBLE = """
             p.description IS NOT NULL
              AND p.garment_role IS NOT NULL
              AND p.primary_color IS NOT NULL
              AND p.text_embedding IS NOT NULL
              AND p.retired_at IS NULL
              AND p.audited_at IS NOT NULL
              AND NOT p.open_retire
            """;

    public static final String OUTFIT_READY = OUTFIT_ELIGIBLE + " AND p.wear_profiled_at IS NOT NULL ";

    private CatalogSqlFragments() {
    }
}
