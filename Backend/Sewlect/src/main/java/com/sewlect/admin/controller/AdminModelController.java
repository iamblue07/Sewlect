package com.sewlect.admin.controller;

import com.sewlect.admin.dto.AdminModelsResponse;
import com.sewlect.admin.dto.SelectModelRequest;
import com.sewlect.admin.service.AdminModelService;
import com.sewlect.common.ai.enums.AiModelRole;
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
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/models")
@AllArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@Tag(name = "Admin - models", description = "Switch the chat and classifier models and swap the embedding model; requires the ADMIN role")
public class AdminModelController {

    private final AdminModelService adminModelService;

    @Operation(summary = "The active model per role, the allow-lists, the guard model and the embedding shadow's progress")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The model settings")
    @GetMapping
    public ResponseEntity<AdminModelsResponse> get() {
        return ResponseEntity.ok(adminModelService.get());
    }

    @Operation(summary = "Select the CHAT or CLASSIFIER model from its allow-list",
            description = "400 for another role or a model outside the allow-list.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The model settings after the change")
    @PutMapping("/{role}")
    public ResponseEntity<AdminModelsResponse> select(@AuthenticationPrincipal Jwt jwt, @PathVariable AiModelRole role,
                                                      @Valid @RequestBody SelectModelRequest request) {
        return ResponseEntity.ok(adminModelService.select(role, request.model(), adminId(jwt)));
    }

    @Operation(summary = "Make the filled shadow embedding model live",
            description = "409 while an embeddings job runs, while the shadow is incomplete or its index is missing, "
                    + "or when the shadow holds the previous model (use rollback).")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The model settings after the swap")
    @PostMapping("/embedding/activate")
    public ResponseEntity<AdminModelsResponse> activate(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(adminModelService.activateEmbedding(adminId(jwt)));
    }

    @Operation(summary = "Swap back to the previously active embedding model",
            description = "409 unless the shadow holds the previous model's complete vectors.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The model settings after the swap")
    @PostMapping("/embedding/rollback")
    public ResponseEntity<AdminModelsResponse> rollback(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(adminModelService.rollbackEmbedding(adminId(jwt)));
    }

    @Operation(summary = "Clear the shadow embedding column, its index and its model",
            description = "409 while an embeddings job runs.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The model settings without a shadow")
    @DeleteMapping("/embedding/shadow")
    public ResponseEntity<AdminModelsResponse> discard(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(adminModelService.discardShadow(adminId(jwt)));
    }

    private UUID adminId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
