package com.sewlect.catalog.config;

import com.sewlect.catalog.properties.CatalogAuditProperties;
import com.sewlect.catalog.properties.CatalogEmbeddingProperties;
import com.sewlect.catalog.properties.CatalogEnrichmentProperties;
import com.sewlect.catalog.properties.CatalogWearProfileProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@EnableConfigurationProperties({CatalogEnrichmentProperties.class, CatalogEmbeddingProperties.class,
        CatalogAuditProperties.class, CatalogWearProfileProperties.class})
public class CatalogPipelineConfig {
}
