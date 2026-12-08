package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.ApplyAuditRequest;
import com.sewlect.catalog.dto.BulkApplyPreviewResponse;
import com.sewlect.catalog.dto.BulkRetirePreviewResponse;
import com.sewlect.catalog.dto.CatalogAuditPageResponse;
import com.sewlect.catalog.dto.CatalogAuditResponse;
import com.sewlect.catalog.dto.VocabularyResponse;
import com.sewlect.catalog.enums.AuditAttribute;
import com.sewlect.catalog.enums.AuditReviewStatus;
import com.sewlect.catalog.enums.AuditVerdict;
import com.sewlect.catalog.service.CatalogAuditReviewService;
import com.sewlect.catalog.service.ProductRetirementService;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.common.persistence.util.PageRequests;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/catalog")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - catalog audit", description = "Review the catalog audit: apply fixes, retire, dismiss and undo; requires the ADMIN role")
public class AdminCatalogAuditController {

    private static final int MAX_PAGE_SIZE = 100;

    private final CatalogAuditReviewService reviewService;
    private final ProductRetirementService productRetirementService;

    @Operation(summary = "List audits worst score first; status defaults to OPEN; size is clamped to 100")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "A page of audits")
    @GetMapping("/audits")
    public ResponseEntity<CatalogAuditPageResponse> list(@RequestParam(required = false) @Nullable AuditReviewStatus status,
                                                         @RequestParam(required = false) @Nullable AuditVerdict verdict,
                                                         @RequestParam(required = false) @Nullable GarmentRole role,
                                                         @RequestParam(defaultValue = "0") int page,
                                                         @RequestParam(defaultValue = "20") int size) {
        int clamped = Math.clamp(size, 1, MAX_PAGE_SIZE);
        return ResponseEntity.ok(reviewService.list(status, verdict, role, PageRequests.of(page, clamped)));
    }

    @Operation(summary = "Get one audit with its product snapshot, scores and suggestions")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit")
    @GetMapping("/audits/{id}")
    public ResponseEntity<CatalogAuditResponse> get(@PathVariable UUID id) {
        return ResponseEntity.ok(reviewService.get(id));
    }

    @Operation(summary = "The distinct values of an audited attribute, most frequent first")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The attribute's values")
    @GetMapping("/vocabulary/{attribute}")
    public ResponseEntity<VocabularyResponse> vocabulary(@PathVariable AuditAttribute attribute) {
        return ResponseEntity.ok(reviewService.vocabulary(attribute));
    }

    @Operation(summary = "Apply the accepted changes to the product",
            description = "Each value must already exist in the attribute's column. An article-type change also sets the "
                    + "categories and the garment role. Any open audit can be applied, whatever its verdict, and any "
                    + "of the four attributes can be changed. Each recorded change is SUGGESTED when its value is the "
                    + "judge's choice for that attribute, MANUAL otherwise. 409 unless the audit is OPEN.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit, now APPLIED, with the before-values")
    @PostMapping("/audits/{id}/apply")
    public ResponseEntity<CatalogAuditResponse> apply(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id,
                                                      @Valid @RequestBody ApplyAuditRequest request) {
        return ResponseEntity.ok(reviewService.apply(id, request.changes(), adminId(jwt)));
    }

    @Operation(summary = "Restore the before-values of an applied audit; 409 unless it is APPLIED")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit, OPEN again")
    @PostMapping("/audits/{id}/revert")
    public ResponseEntity<CatalogAuditResponse> revert(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(reviewService.revert(id, adminId(jwt)));
    }

    @Operation(summary = "Retire the audited product; undo with reopen; 409 unless the audit is OPEN")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit, now RETIRED")
    @PostMapping("/audits/{id}/retire")
    public ResponseEntity<CatalogAuditResponse> retire(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(reviewService.retire(id, adminId(jwt)));
    }

    @Operation(summary = "Dismiss the audit; undo with reopen; 409 unless it is OPEN")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit, now DISMISSED")
    @PostMapping("/audits/{id}/dismiss")
    public ResponseEntity<CatalogAuditResponse> dismiss(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(reviewService.dismiss(id, adminId(jwt)));
    }

    @Operation(summary = "Return a retired or dismissed audit to OPEN; a retired product is restored")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The audit, OPEN again")
    @PostMapping("/audits/{id}/reopen")
    public ResponseEntity<CatalogAuditResponse> reopen(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(reviewService.reopen(id, adminId(jwt)));
    }

    @Operation(summary = "How many open FIX audits and changes a bulk apply at this confidence would take")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The bulk-apply preview")
    @GetMapping("/audits/bulk-preview")
    public ResponseEntity<BulkApplyPreviewResponse> bulkPreview(
            @RequestParam double minConfidence) {
        return ResponseEntity.ok(reviewService.bulkPreview(minConfidence));
    }

    @Operation(summary = "How many open RETIRE audits a bulk retire would retire: those whose single_item score "
            + "is at or below maxScore")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The bulk-retire preview")
    @GetMapping("/audits/bulk-retire-preview")
    public ResponseEntity<BulkRetirePreviewResponse> bulkRetirePreview(
            @Parameter(description = "The highest single_item score to retire, between 0 and 1 inclusive")
            @RequestParam double maxScore) {
        return ResponseEntity.ok(reviewService.bulkRetirePreview(maxScore));
    }

    @Operation(summary = "Restore a retired product so it can be picked again")
    @StandardApiErrors
    @ApiResponse(responseCode = "204", description = "The product is available again")
    @PostMapping("/products/{id}/restore")
    public ResponseEntity<Void> restore(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        productRetirementService.restore(id, adminId(jwt));
        return ResponseEntity.noContent().build();
    }

    private UUID adminId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
