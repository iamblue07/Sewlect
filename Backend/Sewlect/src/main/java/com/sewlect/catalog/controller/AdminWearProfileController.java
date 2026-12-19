package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.AdminWearProfileResponse;
import com.sewlect.catalog.dto.WearProfileUpdateRequest;
import com.sewlect.catalog.service.AdminWearProfileService;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/catalog/products")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - wear facts", description = "Read and fix a piece's wear facts by hand; requires the ADMIN role")
public class AdminWearProfileController {

    private final AdminWearProfileService wearProfileService;

    @Operation(summary = "A piece's wear facts, with each value's source and the options for its garment role")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The wear facts")
    @GetMapping("/{productId}/wear-profile")
    public ResponseEntity<AdminWearProfileResponse> get(@PathVariable UUID productId) {
        return ResponseEntity.ok(wearProfileService.get(productId));
    }

    @Operation(summary = "Fix some of a piece's wear facts by hand",
            description = "Only the attributes sent change. Each is stored with source MANUAL, and no wear-profile "
                    + "job overwrites it. profiledAt is unchanged. 400 when a value is not one of the attribute's "
                    + "options or the attribute does not apply to the garment role.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The wear facts after the change")
    @PutMapping("/{productId}/wear-profile")
    public ResponseEntity<AdminWearProfileResponse> update(@AuthenticationPrincipal Jwt jwt,
                                                           @PathVariable UUID productId,
                                                           @Valid @RequestBody WearProfileUpdateRequest request) {
        UUID adminId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(wearProfileService.update(productId, request.facts(), adminId));
    }
}
