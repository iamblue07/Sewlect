package com.sewlect.admin.controller;

import com.sewlect.admin.dto.AdminOverviewResponse;
import com.sewlect.admin.service.AdminOverviewService;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin/overview")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - overview", description = "Catalog counts, models, running jobs and health at a glance; requires the ADMIN role")
public class AdminOverviewController {

    private final AdminOverviewService adminOverviewService;

    @Operation(summary = "Catalog counts, active models and shadow progress, running jobs, Redis and database health")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The admin overview")
    @GetMapping
    public ResponseEntity<AdminOverviewResponse> overview() {
        return ResponseEntity.ok(adminOverviewService.overview());
    }
}
