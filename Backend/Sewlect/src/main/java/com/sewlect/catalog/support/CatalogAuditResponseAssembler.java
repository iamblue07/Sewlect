package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.dto.AuditProductSnapshot;
import com.sewlect.catalog.dto.AuditSuggestionResponse;
import com.sewlect.catalog.dto.CatalogAuditPageResponse;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.dto.FieldChangeResponse;
import com.sewlect.catalog.dto.RankedOptionResponse;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.common.time.support.UtcInstants;
import lombok.AllArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@AllArgsConstructor
public class CatalogAuditResponseAssembler {

    private final CatalogAuditJsonCodec codec;

    public CatalogAuditPageResponse toPage(Page<CatalogAudit> page) {
        return new CatalogAuditPageResponse(page.getContent().stream().map(this::toResponse).toList(),
                page.getNumber(), page.getSize(), page.getTotalElements(), page.getTotalPages());
    }

    public CatalogAuditResponse toResponse(CatalogAudit audit) {
        List<FieldChangeResponse> changes = audit.getAppliedChanges() == null
                ? List.of()
                : codec.decodeChanges(audit.getAppliedChanges()).stream()
                .map(change -> new FieldChangeResponse(change.field(), change.before(), change.after(),
                        change.source()))
                .toList();
        return new CatalogAuditResponse(
                audit.getId(),
                audit.getJobId(),
                toSnapshot(audit.getProduct()),
                audit.getClassifierModel(),
                audit.getVerdict(),
                audit.getReviewStatus(),
                audit.getScore(),
                codec.decodeChecks(audit.getScores()),
                codec.decodeChecks(audit.getThresholds()),
                codec.decodeSuggestions(audit.getSuggestions()).stream().map(this::toSuggestion).toList(),
                changes,
                UtcInstants.fromUtc(audit.getReviewedAt()),
                UtcInstants.fromUtc(audit.getCreatedAt()));
    }

    private AuditProductSnapshot toSnapshot(Product product) {
        return new AuditProductSnapshot(
                product.getId(),
                product.getProductDisplayName(),
                product.getImageUrl(),
                product.getDescription(),
                product.getBasePrice(),
                product.getCurrency(),
                product.getGarmentRole(),
                product.isRetired(),
                product.getGender(),
                product.getArticleType(),
                product.getBaseColour(),
                product.getUsage(),
                UtcInstants.fromUtc(product.getAuditedAt()));
    }

    private AuditSuggestionResponse toSuggestion(AuditSuggestion suggestion) {
        return new AuditSuggestionResponse(
                suggestion.attribute(),
                suggestion.current(),
                suggestion.suggested(),
                suggestion.confidence(),
                suggestion.currentProbability(),
                suggestion.differsFromCurrent(),
                suggestion.top().stream()
                        .map(option -> new RankedOptionResponse(option.value(), option.probability()))
                        .toList());
    }
}
