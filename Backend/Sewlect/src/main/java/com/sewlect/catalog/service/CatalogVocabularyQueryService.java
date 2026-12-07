package com.sewlect.catalog.service;

import com.sewlect.catalog.config.CatalogVocabularyCacheConfig;
import com.sewlect.catalog.domain.VocabularyEntry;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.repository.ProductRepository;
import lombok.AllArgsConstructor;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Service
@AllArgsConstructor
public class CatalogVocabularyQueryService {

    private final ProductRepository productRepository;

    @Cacheable(CatalogVocabularyCacheConfig.CATALOG_OCCASIONS_CACHE)
    @Transactional(readOnly = true)
    public List<String> findOccasions() {
        return productRepository.findDistinctOccasions();
    }

    @Transactional(readOnly = true)
    public List<VocabularyEntry> frequencies(AuditAttribute attribute) {
        List<ProductRepository.ValueFrequency> rows = switch (attribute) {
            case GENDER -> productRepository.findGenderFrequencies();
            case ARTICLE_TYPE -> productRepository.findArticleTypeFrequencies();
            case BASE_COLOUR -> productRepository.findBaseColourFrequencies();
            case USAGE -> productRepository.findUsageFrequencies();
        };
        return rows.stream().map(row -> new VocabularyEntry(row.getTerm(), row.getFrequency())).toList();
    }

    @Transactional(readOnly = true)
    public Map<AuditAttribute, List<VocabularyEntry>> allFrequencies() {
        Map<AuditAttribute, List<VocabularyEntry>> vocabulary = new EnumMap<>(AuditAttribute.class);
        for (AuditAttribute attribute : AuditAttribute.values()) {
            vocabulary.put(attribute, frequencies(attribute));
        }
        return vocabulary;
    }

    @Transactional(readOnly = true)
    public boolean contains(AuditAttribute attribute, String value) {
        return switch (attribute) {
            case GENDER -> productRepository.existsByGender(value);
            case ARTICLE_TYPE -> productRepository.existsByArticleType(value);
            case BASE_COLOUR -> productRepository.existsByBaseColour(value);
            case USAGE -> productRepository.existsByUsage(value);
        };
    }
}
