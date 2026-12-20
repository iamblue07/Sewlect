package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.domain.ProductPinRepair;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.enums.CatalogField;
import com.sewlect.catalog.enums.OpenRowPinRepair;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.AuditVerdictResolver;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.persistence.support.DatabaseUuidOrder;
import com.sewlect.common.taxonomy.enums.PinnedAttribute;
import com.sewlect.common.taxonomy.support.PinnedAttributeValues;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.Limit;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
public class AuditPinRepairService {

    private final ProductRepository productRepository;
    private final CatalogAuditRepository catalogAuditRepository;
    private final ProductAttributeEditor productAttributeEditor;
    private final ProductChangeNotifier productChangeNotifier;
    private final PinnedAttributeValues pinnedAttributeValues;
    private final AuditAttributePins pins;
    private final CatalogAuditJsonCodec codec;
    private final AuditVerdictResolver verdictResolver;
    private final Clock clock;

    @Transactional(readOnly = true)
    public List<UUID> findProductsToRestore(UUID after, int limit) {
        List<UUID> ids = new ArrayList<>();
        for (PinnedAttribute attribute : PinnedAttribute.values()) {
            pinnedAttributeValues.articleTypesByPin(attribute).forEach((pin, articleTypes) ->
                    ids.addAll(findViolations(attribute, articleTypes, pin, after, limit)));
        }
        return ids.stream().distinct().sorted(DatabaseUuidOrder.COMPARATOR).limit(limit).toList();
    }

    @Transactional(readOnly = true)
    public long countProductsToRestore() {
        long count = 0;
        for (PinnedAttribute attribute : PinnedAttribute.values()) {
            for (Map.Entry<String, Set<String>> group : pinnedAttributeValues.articleTypesByPin(attribute).entrySet()) {
                count += countViolations(attribute, group.getValue(), group.getKey());
            }
        }
        return count;
    }

    @Transactional(readOnly = true)
    public List<UUID> findOpenRowsToTrim(UUID after, int limit) {
        return openRowsToTrim().stream()
                .filter(id -> DatabaseUuidOrder.isAfter(id, after))
                .limit(limit)
                .toList();
    }

    @Transactional(readOnly = true)
    public long countOpenRowsToTrim() {
        return openRowsToTrim().size();
    }

    @Transactional
    public ProductPinRepair repairProduct(UUID productId, boolean dryRun, @Nullable UUID reviewerId) {
        List<CatalogAudit> appliedRows = catalogAuditRepository.findForUpdateByProductIdAndStatus(productId,
                AuditReviewStatus.APPLIED);
        Product product = productRepository.findById(productId).orElse(null);
        if (product == null || product.isRetired()) {
            return ProductPinRepair.NOTHING;
        }
        Map<CatalogField, String> violated = violatedPins(product);
        if (violated.isEmpty()) {
            return ProductPinRepair.NOTHING;
        }

        int trimmed = 0;
        int dismissed = 0;
        for (CatalogAudit audit : appliedRows) {
            List<FieldChange> changes = audit.getAppliedChanges() == null
                    ? List.of()
                    : codec.decodeChanges(audit.getAppliedChanges());
            List<FieldChange> kept = changes.stream().filter(change -> !movedAwayFromPin(change, violated)).toList();
            if (kept.size() == changes.size()) {
                continue;
            }
            if (kept.isEmpty()) {
                dismissed++;
                if (!dryRun) {
                    audit.setAppliedChanges(null);
                    review(audit, AuditReviewStatus.DISMISSED, reviewerId);
                }
            } else {
                trimmed++;
                if (!dryRun) {
                    audit.setAppliedChanges(codec.encodeChanges(kept));
                }
            }
        }

        if (!dryRun) {
            List<FieldChange> restored = productAttributeEditor.enforcePins(product);
            if (!restored.isEmpty()) {
                productChangeNotifier.notifyAfterCommit(Set.of(productId), ProductAttributeEditor.changeKind(restored));
            }
        }
        return new ProductPinRepair(true, trimmed, dismissed);
    }

    @Transactional
    public OpenRowPinRepair repairOpenRow(UUID auditId, boolean dryRun, @Nullable UUID reviewerId) {
        CatalogAudit audit = catalogAuditRepository.findForUpdate(auditId).orElse(null);
        if (audit == null || audit.getReviewStatus() != AuditReviewStatus.OPEN) {
            return OpenRowPinRepair.UNCHANGED;
        }
        OpenRowPlan plan = plan(audit.getVerdict(), audit.getProduct().getArticleType(), audit.getSuggestions(),
                audit.getScores(), audit.getThresholds());
        if (plan.outcome() == OpenRowPinRepair.UNCHANGED) {
            return OpenRowPinRepair.UNCHANGED;
        }
        if (!dryRun) {
            if (plan.suggestionsRemoved()) {
                audit.setSuggestions(codec.encodeSuggestions(plan.kept()));
            }
            if (plan.outcome() == OpenRowPinRepair.DISMISSED) {
                review(audit, AuditReviewStatus.DISMISSED, reviewerId);
            }
        }
        return plan.outcome();
    }

    private List<UUID> openRowsToTrim() {
        return catalogAuditRepository.findPinCandidates(AuditReviewStatus.OPEN,
                        pinnedAttributeValues.pinnedArticleTypes()).stream()
                .filter(row -> plan(row.getVerdict(), row.getArticleType(), row.getSuggestions(), row.getScores(),
                        row.getThresholds()).outcome() != OpenRowPinRepair.UNCHANGED)
                .map(CatalogAuditRepository.AuditPinCandidate::getId)
                .sorted(DatabaseUuidOrder.COMPARATOR)
                .toList();
    }

    private OpenRowPlan plan(AuditVerdict verdict, @Nullable String articleType, String suggestionsJson,
                             String scoresJson, String thresholdsJson) {
        List<AuditSuggestion> suggestions = codec.decodeSuggestions(suggestionsJson);
        List<AuditSuggestion> kept = suggestions.stream()
                .filter(suggestion -> !pins.pinned(articleType, suggestion.attribute()))
                .toList();
        boolean removed = kept.size() != suggestions.size();
        boolean dismiss = switch (verdict) {
            case FIX -> removed && kept.stream().noneMatch(AuditSuggestion::differsFromCurrent);
            case REVIEW -> onlyPinnedChecksAreLow(articleType, codec.decodeChecks(scoresJson),
                    codec.decodeChecks(thresholdsJson));
            case RETIRE, OK -> false;
        };
        if (dismiss) {
            return new OpenRowPlan(OpenRowPinRepair.DISMISSED, kept, removed);
        }
        return new OpenRowPlan(removed ? OpenRowPinRepair.TRIMMED : OpenRowPinRepair.UNCHANGED, kept, removed);
    }

    private boolean onlyPinnedChecksAreLow(@Nullable String articleType, Map<AuditCheck, Double> scores,
                                           Map<AuditCheck, Double> thresholds) {
        boolean pinnedCheckLow = false;
        for (AuditCheck check : AuditCheck.values()) {
            if (!verdictResolver.isLow(scores, thresholds, check)) {
                continue;
            }
            AuditAttribute attribute = check.attribute();
            if (attribute == null || !pins.pinned(articleType, attribute)) {
                return false;
            }
            pinnedCheckLow = true;
        }
        return pinnedCheckLow;
    }

    private Map<CatalogField, String> violatedPins(Product product) {
        Map<CatalogField, String> violated = new EnumMap<>(CatalogField.class);
        pins.pins(product.getArticleType()).forEach((attribute, pin) -> {
            CatalogField field = attribute.field();
            if (!pin.equals(field.read(product))) {
                violated.put(field, pin);
            }
        });
        return violated;
    }

    private static boolean movedAwayFromPin(FieldChange change, Map<CatalogField, String> violated) {
        String pin = violated.get(change.field());
        return pin != null && !Objects.equals(change.after(), pin);
    }

    private List<UUID> findViolations(PinnedAttribute attribute, Set<String> articleTypes, String pin, UUID after,
                                      int limit) {
        return switch (attribute) {
            case USAGE -> productRepository.findUsagePinViolationsAfter(articleTypes, pin, after, Limit.of(limit));
        };
    }

    private long countViolations(PinnedAttribute attribute, Set<String> articleTypes, String pin) {
        return switch (attribute) {
            case USAGE -> productRepository.countUsagePinViolations(articleTypes, pin);
        };
    }

    private record OpenRowPlan(OpenRowPinRepair outcome, List<AuditSuggestion> kept, boolean suggestionsRemoved) {
    }

    private void review(CatalogAudit audit, AuditReviewStatus status, @Nullable UUID reviewerId) {
        audit.setReviewStatus(status);
        audit.setReviewedBy(reviewerId);
        audit.setReviewedAt(LocalDateTime.now(clock));
    }
}
