package com.sewlect.identity.controller;

import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.identity.dto.AvatarResponse;
import com.sewlect.identity.dto.PresignedUploadResponse;
import com.sewlect.identity.service.AvatarService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users/me/avatar")
@AllArgsConstructor
@Tag(name = "Profile picture", description = "The caller's profile picture: presigned upload, confirm and delete")
public class AvatarController {

    private final AvatarService avatarService;

    @Operation(summary = "Issue a presigned PUT URL for a JPEG profile picture, valid for a short time")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "A presigned upload URL for the profile picture")
    @PostMapping("/upload-url")
    public ResponseEntity<PresignedUploadResponse> generateUploadUrl(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(avatarService.generateUploadUrl(UUID.fromString(jwt.getSubject())));
    }

    @Operation(summary = "Confirm the uploaded profile picture; 400 when nothing was uploaded")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The confirmed profile picture")
    @PostMapping("/confirm")
    public ResponseEntity<AvatarResponse> confirmUpload(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(avatarService.confirmUpload(UUID.fromString(jwt.getSubject())));
    }

    @Operation(summary = "Remove the profile picture; idempotent")
    @StandardApiErrors
    @ApiResponse(responseCode = "204", description = "The profile picture was removed")
    @DeleteMapping
    public ResponseEntity<Void> delete(@AuthenticationPrincipal Jwt jwt) {
        avatarService.delete(UUID.fromString(jwt.getSubject()));
        return ResponseEntity.noContent().build();
    }
}
