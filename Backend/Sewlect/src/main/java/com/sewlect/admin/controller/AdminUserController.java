package com.sewlect.admin.controller;

import com.sewlect.admin.dto.AdminUserPageResponse;
import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.admin.dto.ChangeUserRoleRequest;
import com.sewlect.admin.service.AdminUserService;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.common.persistence.util.PageRequests;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/users")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - users", description = "Find accounts by email and grant or remove Premium; requires the ADMIN role")
public class AdminUserController {

    public static final int DEFAULT_PAGE_SIZE = 20;
    public static final int MAX_PAGE_SIZE = 50;

    private final AdminUserService adminUserService;

    @Operation(summary = "Find accounts whose email starts with the query, ordered by email",
            description = "The query is trimmed and lower-cased; an empty query lists every account. size is "
                    + "clamped to 50.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "A page of accounts with their role, sign-up date, completed "
            + "try-ons and free-render state")
    @GetMapping
    public ResponseEntity<AdminUserPageResponse> search(
            @Parameter(description = "The start of the email address") @RequestParam(defaultValue = "") String query,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(adminUserService.search(query, PageRequests.of(page, clampSize(size))));
    }

    @Operation(summary = "Grant or remove Premium",
            description = "role is USER or PREMIUM. 400 for ADMIN; 404 for an unknown account; 409 when the account "
                    + "is an ADMIN or the caller. The change applies at the account's next try-on submit, without "
                    + "a new sign-in.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The account after the change")
    @PutMapping("/{userId}/role")
    public ResponseEntity<AdminUserResponse> changeRole(@AuthenticationPrincipal Jwt jwt, @PathVariable UUID userId,
                                                        @Valid @RequestBody ChangeUserRoleRequest request) {
        UUID adminId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(adminUserService.changeRole(adminId, userId, request.role()));
    }

    private int clampSize(int size) {
        if (size < 1) {
            return DEFAULT_PAGE_SIZE;
        }
        return Math.min(size, MAX_PAGE_SIZE);
    }
}
