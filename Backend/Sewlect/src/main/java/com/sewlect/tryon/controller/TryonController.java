package com.sewlect.tryon.controller;

import com.sewlect.common.exception.dto.ErrorResponse;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.common.persistence.util.PageRequests;
import com.sewlect.tryon.dto.TryonPageResponse;
import com.sewlect.tryon.dto.TryonQuotaResponse;
import com.sewlect.tryon.dto.TryonStatusResponse;
import com.sewlect.tryon.dto.TryonSubmitRequest;
import com.sewlect.tryon.properties.TryonHistoryProperties;
import com.sewlect.tryon.service.TryonRequestService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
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
@RequestMapping("/api/v1/tryon")
@AllArgsConstructor
@EnableConfigurationProperties(TryonHistoryProperties.class)
@Tag(name = "Virtual try-on", description = "Asynchronous try-on jobs rendering the caller wearing an outfit")
public class TryonController {

    private final TryonRequestService tryonRequestService;
    private final TryonHistoryProperties historyProperties;

    @Operation(summary = "Submit a try-on job; returns immediately with a PENDING job, poll the status endpoint for the result",
            description = "Returning the in-flight job or reusing a completed render is free and always allowed. A new "
                    + "render, a redo included, needs a PREMIUM or ADMIN account, or the account's one free render: "
                    + "a USER account claims it here, keeps it once the render completes, and gets it back if the "
                    + "render fails. Access is read from the database, so a role change applies at once.")
    @StandardApiErrors
    @ApiResponse(responseCode = "403",
            description = "Try-on is a Premium feature and this account's free render is used (or in flight)",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "429",
            description = "The caller's hourly try-on submission budget is exhausted",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "503",
            description = "The try-on queue is full; nothing was started and the free render is kept",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "202", description = "The try-on job was accepted")
    @PostMapping
    public ResponseEntity<TryonStatusResponse> submit(@AuthenticationPrincipal Jwt jwt,
                                                      @Valid @RequestBody TryonSubmitRequest request) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.status(HttpStatus.ACCEPTED)
                .body(tryonRequestService.submit(userId, request.outfitId(), Boolean.TRUE.equals(request.fresh())));
    }

    @Operation(summary = "Get the caller's try-on submission budget for the current hour; never rate-limited and consumes nothing",
            description = "resetsAt is null when nothing was submitted in the current window; freeTryonAvailable says "
                    + "whether a USER account can still start its one free render; 503 when the rate limiter is "
                    + "unavailable")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The caller's remaining try-on renders this hour")
    @ApiResponse(responseCode = "503",
            description = "The rate limiter is unavailable; hide the count, submit still answers for itself",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @GetMapping("/quota")
    public ResponseEntity<TryonQuotaResponse> getQuota(@AuthenticationPrincipal Jwt jwt) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(tryonRequestService.getQuota(userId));
    }

    @Operation(summary = "List the caller's completed try-ons, newest first, each with a freshly presigned result-image URL; size is clamped to the configured maximum")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "A page of the caller's completed try-ons")
    @GetMapping
    public ResponseEntity<TryonPageResponse> listOwn(@AuthenticationPrincipal Jwt jwt,
                                                     @RequestParam(defaultValue = "0") int page,
                                                     @RequestParam(defaultValue = "20") int size) {
        UUID userId = UUID.fromString(jwt.getSubject());
        Pageable pageable = PageRequests.of(page, clampSize(size));
        return ResponseEntity.ok(tryonRequestService.listOwn(userId, pageable));
    }

    @Operation(summary = "Get the caller's current try-on for an outfit without submitting one: the in-flight job, else the newest COMPLETE render still valid for the current front photo",
            description = "Read-only and not rate-limited; returns 404 when the outfit has neither")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The caller's current try-on for the outfit")
    @GetMapping("/latest")
    public ResponseEntity<TryonStatusResponse> findLatest(@AuthenticationPrincipal Jwt jwt,
                                                          @RequestParam UUID outfitId) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(tryonRequestService.findLatest(userId, outfitId));
    }

    @Operation(summary = "Poll a try-on job; COMPLETE carries a presigned result-image URL, FAILED carries a reason",
            description = "totalSteps and completedSteps count garments; currentProductId is the garment being fitted while PROCESSING")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The try-on job's status")
    @GetMapping("/{requestId}")
    public ResponseEntity<TryonStatusResponse> getStatus(@AuthenticationPrincipal Jwt jwt,
                                                         @PathVariable UUID requestId) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(tryonRequestService.getStatus(userId, requestId));
    }

    private int clampSize(int size) {
        if (size < 1) {
            return historyProperties.defaultPageSize();
        }
        return Math.min(size, historyProperties.maxPageSize());
    }
}
