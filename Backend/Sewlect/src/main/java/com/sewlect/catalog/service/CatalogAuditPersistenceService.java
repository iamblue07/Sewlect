package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditOutcome;
import com.sewlect.catalog.domain.AuditRunSettings;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.EnumMap;
import java.util.Map;
import java.util.UUID;

@Service
@AllArgsConstructor
public class CatalogAuditPersistenceService {

    private final CatalogAuditRepository catalogAuditRepository;
    private final ProductRepository productRepository;
    private final CatalogAuditJsonCodec codec;
    private final Clock clock;

    @Transactional
    public CatalogAudit record(UUID jobId, UUID productId, AuditRunSettings settings, AuditOutcome outcome) {
        LocalDateTime now = LocalDateTime.now(clock);
        catalogAuditRepository.supersedeOpen(productId, AuditReviewStatus.OPEN, AuditReviewStatus.SUPERSEDED, now);
        productRepository.markAudited(productId, now);
        CatalogAudit audit = CatalogAudit.builder()
                .jobId(jobId)
                .product(productRepository.getReferenceById(productId))
                .classifierModel(settings.model())
                .thresholds(codec.encodeChecks(effectiveThresholds(settings)))
                .scores(codec.encodeChecks(outcome.scores()))
                .suggestions(codec.encodeSuggestions(outcome.suggestions()))
                .score(outcome.score())
                .verdict(outcome.verdict())
                .reviewStatus(outcome.verdict() == AuditVerdict.OK ? AuditReviewStatus.DISMISSED : AuditReviewStatus.OPEN)
                .build();
        CatalogAudit saved = catalogAuditRepository.save(audit);
        productRepository.refreshOpenRetire(productId);
        return saved;
    }

    private Map<AuditCheck, Double> effectiveThresholds(AuditRunSettings settings) {
        Map<AuditCheck, Double> thresholds = new EnumMap<>(AuditCheck.class);
        for (AuditCheck check : AuditCheck.values()) {
            thresholds.put(check, settings.threshold(check));
        }
        return thresholds;
    }
}
