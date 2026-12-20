package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.AuditSuggestion;
import com.sewlect.catalog.domain.FieldChange;
import com.sewlect.catalog.dto.BulkApplyPreviewResponse;
import com.sewlect.catalog.dto.BulkRetirePreviewResponse;
import com.sewlect.catalog.dto.CatalogAuditPageResponse;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.dto.VocabularyResponse;
import com.sewlect.catalog.dto.VocabularyValueResponse;
import com.sewlect.catalog.entity.CatalogAudit;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditCheck;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.properties.CatalogAuditReviewProperties;
import com.sewlect.catalog.repository.CatalogAuditRepository;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.catalog.support.AuditAttributePins;
import com.sewlect.catalog.support.CatalogAuditJsonCodec;
import com.sewlect.catalog.support.CatalogAuditResponseAssembler;
import com.sewlect.catalog.support.ProductChangeNotifier;
import com.sewlect.common.exception.ConflictException;
import com.sewlect.common.exception.FieldValidationException;
import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.logging.support.SecurityEventLogger;
import com.sewlect.common.persistence.support.PageSizes;
import com.sewlect.common.persistence.support.PageRequests;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(CatalogAuditReviewProperties.class)
public class CatalogAuditReviewService {

    private static final Sort WORST_FIRST = Sort.by(Sort.Order.asc("score"), Sort.Order.asc("id"));
    private static final Set<AuditReviewStatus> REOPENABLE = Set.of(AuditReviewStatus.RETIRED, AuditReviewStatus.DISMISSED);

    private final CatalogAuditRepository catalogAuditRepository;
    private final CatalogVocabularyQueryService vocabularyQueryService;
    private final ProductAttributeEditor productAttributeEditor;
    private final ProductRetirementService productRetirementService;
    private final ProductChangeNotifier productChangeNotifier;
    private final CatalogAuditJsonCodec codec;
    private final CatalogAuditResponseAssembler assembler;
    private final SecurityEventLogger securityEventLogger;
    private final AuditAttributePins pins;
    private final Clock clock;
    private final ProductRepository productRepository;
    private final CatalogAuditReviewProperties properties;

    @Transactional(readOnly = true)
    public CatalogAuditPageResponse list(@Nullable AuditReviewStatus status, @Nullable AuditVerdict verdict,
                                         @Nullable GarmentRole role, int pageNumber, @Nullable Integer size) {
        Pageable pageable = PageRequests.of(pageNumber, PageSizes.clampToRange(size, properties.pageLimits()));
        Specification<CatalogAudit> specification = (root, query, builder) ->
                builder.equal(root.get("reviewStatus"), status != null ? status : AuditReviewStatus.OPEN);
        if (verdict != null) {
            specification = specification.and((root, query, builder) -> builder.equal(root.get("verdict"), verdict));
        }
        if (role != null) {
            specification = specification.and((root, query, builder) ->
                    builder.equal(root.get("product").get("garmentRole"), role));
        }
        Pageable sorted = PageRequest.of(pageable.getPageNumber(), pageable.getPageSize(), WORST_FIRST);
        return assembler.toPage(catalogAuditRepository.findAll(specification, sorted));
    }

    @Transactional(readOnly = true)
    public CatalogAuditResponse get(UUID auditId) {
        return assembler.toResponse(catalogAuditRepository.findWithProductById(auditId)
                .orElseThrow(() -> notFound(auditId)));
    }

    public VocabularyResponse vocabulary(AuditAttribute attribute) {
        return new VocabularyResponse(attribute, vocabularyQueryService.frequencies(attribute).stream()
                .map(entry -> new VocabularyValueResponse(entry.value(), entry.frequency()))
                .toList());
    }

    @Transactional
    public CatalogAuditResponse apply(UUID auditId, Map<AuditAttribute, String> changes, UUID adminId) {
        CatalogAudit audit = lock(auditId);
        requireStatus(audit, AuditReviewStatus.OPEN);
        validateVocabulary(changes);
        validatePins(audit.getProduct(), changes);
        applyChanges(audit, changes, adminId);
        securityEventLogger.catalogAuditApplied(adminId, auditId, audit.getProduct().getId());
        return assembler.toResponse(audit);
    }

    @Transactional
    public CatalogAuditResponse revert(UUID auditId, UUID adminId) {
        CatalogAudit audit = lock(auditId);
        requireStatus(audit, AuditReviewStatus.APPLIED);
        List<FieldChange> changes = audit.getAppliedChanges() == null
                ? List.of()
                : codec.decodeChanges(audit.getAppliedChanges());
        Product product = audit.getProduct();
        productAttributeEditor.restore(product, changes);
        notifyChanged(product, changes);
        audit.setAppliedChanges(null);
        markOpen(audit);
        securityEventLogger.catalogAuditReverted(adminId, auditId, product.getId());
        return assembler.toResponse(audit);
    }

    @Transactional
    public CatalogAuditResponse retire(UUID auditId, UUID adminId) {
        CatalogAudit audit = lock(auditId);
        requireStatus(audit, AuditReviewStatus.OPEN);
        productRetirementService.retire(audit.getProduct().getId(), adminId);
        review(audit, AuditReviewStatus.RETIRED, adminId);
        return assembler.toResponse(audit);
    }

    @Transactional
    public CatalogAuditResponse dismiss(UUID auditId, UUID adminId) {
        CatalogAudit audit = lock(auditId);
        requireStatus(audit, AuditReviewStatus.OPEN);
        review(audit, AuditReviewStatus.DISMISSED, adminId);
        securityEventLogger.catalogAuditDismissed(adminId, auditId);
        return assembler.toResponse(audit);
    }

    @Transactional
    public CatalogAuditResponse reopen(UUID auditId, UUID adminId) {
        CatalogAudit audit = lock(auditId);
        if (!REOPENABLE.contains(audit.getReviewStatus())) {
            throw new ConflictException("Only a retired or dismissed audit can be reopened; this one is "
                    + audit.getReviewStatus());
        }
        if (audit.getReviewStatus() == AuditReviewStatus.RETIRED) {
            productRetirementService.restore(audit.getProduct().getId(), adminId);
        }
        markOpen(audit);
        securityEventLogger.catalogAuditReopened(adminId, auditId);
        return assembler.toResponse(audit);
    }

    @Transactional(readOnly = true)
    public BulkApplyPreviewResponse bulkPreview(double minConfidence) {
        requireUnitInterval(JobParameter.MIN_CONFIDENCE.fieldName(), minConfidence);
        long audits = 0;
        long changes = 0;
        for (CatalogAuditRepository.AuditSuggestions row : openFixes()) {
            Map<AuditAttribute, String> qualifying = qualifyingChanges(row.getArticleType(),
                    codec.decodeSuggestions(row.getSuggestions()), minConfidence);
            if (!qualifying.isEmpty()) {
                audits++;
                changes += qualifying.size();
            }
        }
        return new BulkApplyPreviewResponse(minConfidence, audits, changes);
    }

    @Transactional(readOnly = true)
    public List<UUID> findBulkCandidates(double minConfidence) {
        return openFixes().stream()
                .filter(row -> !qualifyingChanges(row.getArticleType(), codec.decodeSuggestions(row.getSuggestions()),
                        minConfidence).isEmpty())
                .map(CatalogAuditRepository.AuditSuggestions::getId)
                .toList();
    }

    @Transactional
    public boolean applySuggested(UUID auditId, double minConfidence, @Nullable UUID adminId) {
        CatalogAudit audit = lock(auditId);
        if (audit.getReviewStatus() != AuditReviewStatus.OPEN || audit.getVerdict() != AuditVerdict.FIX) {
            return false;
        }
        Map<AuditAttribute, String> changes = qualifyingChanges(audit.getProduct().getArticleType(),
                codec.decodeSuggestions(audit.getSuggestions()), minConfidence);
        if (changes.isEmpty()) {
            return false;
        }
        applyChanges(audit, changes, adminId);
        return true;
    }

    @Transactional(readOnly = true)
    public BulkRetirePreviewResponse bulkRetirePreview(double maxScore) {
        requireUnitInterval(JobParameter.MAX_SCORE.fieldName(), maxScore);
        return new BulkRetirePreviewResponse(maxScore, findBulkRetireCandidates(maxScore).size());
    }

    @Transactional(readOnly = true)
    public List<UUID> findBulkRetireCandidates(double maxScore) {
        return catalogAuditRepository.findScoresOldestFirst(AuditReviewStatus.OPEN, AuditVerdict.RETIRE).stream()
                .filter(row -> singleItemAtOrBelow(row.getScores(), maxScore))
                .map(CatalogAuditRepository.AuditScores::getId)
                .toList();
    }

    @Transactional
    public boolean retireIfStillCandidate(UUID auditId, double maxScore, @Nullable UUID adminId) {
        CatalogAudit audit = lock(auditId);
        if (audit.getReviewStatus() != AuditReviewStatus.OPEN || audit.getVerdict() != AuditVerdict.RETIRE
                || !singleItemAtOrBelow(audit.getScores(), maxScore)) {
            return false;
        }
        productRetirementService.retire(audit.getProduct().getId(), adminId);
        review(audit, AuditReviewStatus.RETIRED, adminId);
        return true;
    }

    public static void requireUnitInterval(String field, double value) {
        if (value < 0 || value > 1) {
            throw new FieldValidationException(Map.of(field, "must be between 0 and 1"));
        }
    }

    public Map<AuditAttribute, String> qualifyingChanges(@Nullable String articleType, List<AuditSuggestion> suggestions,
                                                         double minConfidence) {
        String resultingArticleType = suggestions.stream()
                .filter(suggestion -> suggestion.attribute() == AuditAttribute.ARTICLE_TYPE)
                .filter(AuditSuggestion::differsFromCurrent)
                .map(AuditSuggestion::suggested)
                .findFirst()
                .orElse(articleType);
        List<AuditSuggestion> differing = suggestions.stream()
                .filter(AuditSuggestion::differsFromCurrent)
                .filter(suggestion -> !pins.pinned(resultingArticleType, suggestion.attribute()))
                .toList();
        if (differing.isEmpty() || differing.stream().anyMatch(suggestion -> suggestion.confidence() < minConfidence)) {
            return Map.of();
        }
        Map<AuditAttribute, String> changes = new EnumMap<>(AuditAttribute.class);
        differing.forEach(suggestion -> changes.put(suggestion.attribute(), suggestion.suggested()));
        return changes;
    }

    private List<CatalogAuditRepository.AuditSuggestions> openFixes() {
        return catalogAuditRepository.findSuggestions(AuditReviewStatus.OPEN, AuditVerdict.FIX);
    }

    private boolean singleItemAtOrBelow(String scores, double maxScore) {
        Double singleItem = codec.decodeChecks(scores).get(AuditCheck.SINGLE_ITEM);
        return singleItem != null && singleItem <= maxScore;
    }

    private Map<AuditAttribute, String> suggestedValues(CatalogAudit audit) {
        Map<AuditAttribute, String> suggested = new EnumMap<>(AuditAttribute.class);
        codec.decodeSuggestions(audit.getSuggestions())
                .forEach(suggestion -> suggested.put(suggestion.attribute(), suggestion.suggested()));
        return suggested;
    }

    private void applyChanges(CatalogAudit audit, Map<AuditAttribute, String> changes, @Nullable UUID adminId) {
        Product product = audit.getProduct();
        List<FieldChange> applied = productAttributeEditor.apply(product, changes, suggestedValues(audit));
        notifyChanged(product, applied);
        audit.setAppliedChanges(codec.encodeChanges(applied));
        review(audit, AuditReviewStatus.APPLIED, adminId);
    }

    private void notifyChanged(Product product, List<FieldChange> changes) {
        if (!changes.isEmpty()) {
            productChangeNotifier.notifyAfterCommit(Set.of(product.getId()), ProductAttributeEditor.changeKind(changes));
        }
    }

    private void validatePins(Product product, Map<AuditAttribute, String> changes) {
        String articleType = changes.getOrDefault(AuditAttribute.ARTICLE_TYPE, product.getArticleType());
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        changes.forEach((attribute, value) -> pins.pin(articleType, attribute)
                .filter(pin -> !pin.equals(value))
                .ifPresent(pin -> fieldErrors.put("changes." + attribute.name(),
                        "is always " + pin + " for " + articleType)));
        if (!fieldErrors.isEmpty()) {
            throw new FieldValidationException(fieldErrors);
        }
    }

    private void validateVocabulary(Map<AuditAttribute, String> changes) {
        Map<String, String> fieldErrors = new LinkedHashMap<>();
        changes.forEach((attribute, value) -> {
            if (!vocabularyQueryService.contains(attribute, value)) {
                fieldErrors.put("changes." + attribute.name(), "is not an existing " + attribute.stateKey() + " value");
            }
        });
        if (!fieldErrors.isEmpty()) {
            throw new FieldValidationException(fieldErrors);
        }
    }

    private void review(CatalogAudit audit, AuditReviewStatus status, @Nullable UUID adminId) {
        audit.setReviewStatus(status);
        audit.setReviewedBy(adminId);
        audit.setReviewedAt(LocalDateTime.now(clock));
        productRepository.refreshOpenRetire(audit.getProduct().getId());
    }

    private void markOpen(CatalogAudit audit) {
        audit.setReviewStatus(AuditReviewStatus.OPEN);
        audit.setReviewedBy(null);
        audit.setReviewedAt(null);
        productRepository.refreshOpenRetire(audit.getProduct().getId());
    }

    private void requireStatus(CatalogAudit audit, AuditReviewStatus expected) {
        if (audit.getReviewStatus() != expected) {
            throw new ConflictException("The audit must be " + expected + " for this action; it is "
                    + audit.getReviewStatus());
        }
    }

    private CatalogAudit lock(UUID auditId) {
        return catalogAuditRepository.findForUpdate(auditId).orElseThrow(() -> notFound(auditId));
    }

    private ResourceNotFoundException notFound(UUID auditId) {
        return new ResourceNotFoundException("Catalog audit not found: " + auditId);
    }
}
