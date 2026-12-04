package com.sewlect.stylist.controller;

import com.sewlect.common.exception.dto.ErrorResponse;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.stylist.dto.StylistStatusResponse;
import com.sewlect.stylist.service.StylistGuardrailService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/stylist/status")
@AllArgsConstructor
@Tag(name = "Stylist", description = "Chat with a fashion stylist that proposes outfit searches and runs them on confirmation")
public class StylistStatusController {

    private final StylistGuardrailService stylistGuardrailService;

    @Operation(summary = "Get whether the stylist is paused for the caller; never rate-limited and consumes nothing",
            description = "pausedUntil is set after repeated blocked or declined messages and null otherwise")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The caller's stylist status")
    @ApiResponse(responseCode = "503", description = "The rate limiter is unavailable",
            content = @Content(mediaType = "application/json", schema = @Schema(implementation = ErrorResponse.class)))
    @GetMapping
    public ResponseEntity<StylistStatusResponse> getStylistStatus(@AuthenticationPrincipal Jwt jwt) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(new StylistStatusResponse(stylistGuardrailService.pausedUntil(userId)));
    }
}
