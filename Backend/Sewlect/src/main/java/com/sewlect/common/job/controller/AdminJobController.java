package com.sewlect.common.job.controller;

import com.sewlect.common.job.dto.AdminJobPageResponse;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.dto.JobTypeResponse;
import com.sewlect.common.job.dto.StartJobRequest;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.AdminJobService;
import com.sewlect.common.exception.dto.ErrorResponse;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.common.persistence.util.PageRequests;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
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

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/jobs")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - jobs", description = "Long-running operator jobs: start, follow, cancel and resume; requires the ADMIN role")
public class AdminJobController {

    private final AdminJobService adminJobService;
    private final AdminJobProperties properties;

    @Operation(summary = "List the job types with their label key, conflict group, accepted parameters and availability",
            description = "available is false, with an unavailableReason, when a job of that type can't start now.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The job types")
    @GetMapping("/types")
    public ResponseEntity<List<JobTypeResponse>> listTypes() {
        return ResponseEntity.ok(adminJobService.listTypes());
    }

    @Operation(summary = "Start a job; each type accepts only its own parameters",
            description = "409 when a job of the same type or conflict group is active; 503 when the job type is unavailable (see /types) or the job queue is full.")
    @StandardApiErrors
    @ApiResponse(responseCode = "503", description = "The job type is unavailable, or the job queue is full",
            content = @Content(mediaType = "application/json", schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "201", description = "The job was queued")
    @PostMapping
    public ResponseEntity<AdminJobResponse> start(@AuthenticationPrincipal Jwt jwt,
                                                  @Valid @RequestBody StartJobRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(adminJobService.start(request, UUID.fromString(jwt.getSubject())));
    }

    @Operation(summary = "List jobs, newest first, optionally by status and job type; size is clamped to the configured maximum",
            description = "Repeat type to list several types (?type=EMBED_MISSING&type=REEMBED_ALL); 400 for an unknown type.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "A page of jobs")
    @GetMapping
    public ResponseEntity<AdminJobPageResponse> list(
            @RequestParam(required = false) @Nullable AdminJobStatus status,
            @Parameter(description = "Job types to include, as listed by /types; repeatable")
            @RequestParam(name = "type", required = false) @Nullable List<String> type,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        int clamped = Math.clamp(size, 1, properties.maxPageSize());
        return ResponseEntity.ok(adminJobService.list(status, type, PageRequests.of(page, clamped)));
    }

    @Operation(summary = "Get one job with its progress, rate and estimated finish")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The job")
    @GetMapping("/{id}")
    public ResponseEntity<AdminJobResponse> get(@PathVariable UUID id) {
        return ResponseEntity.ok(adminJobService.get(id));
    }

    @Operation(summary = "Cancel a job: a running job stops after its current chunk, a queued or interrupted one is cancelled at once")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The job after the cancel request")
    @PostMapping("/{id}/cancel")
    public ResponseEntity<AdminJobResponse> cancel(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(adminJobService.cancel(id, UUID.fromString(jwt.getSubject())));
    }

    @Operation(summary = "Re-queue an interrupted or failed job; it continues from where it stopped",
            description = "409 when another job of its type or conflict group is active; 503 when the job type is unavailable or the job queue is full.")
    @StandardApiErrors
    @ApiResponse(responseCode = "503", description = "The job type is unavailable, or the job queue is full",
            content = @Content(mediaType = "application/json", schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "200", description = "The job was re-queued")
    @PostMapping("/{id}/resume")
    public ResponseEntity<AdminJobResponse> resume(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID id) {
        return ResponseEntity.ok(adminJobService.resume(id, UUID.fromString(jwt.getSubject())));
    }
}
