package com.sewlect.identity.controller;

import com.sewlect.common.exception.dto.ErrorResponse;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import com.sewlect.identity.dto.AccountResponse;
import com.sewlect.identity.dto.AuthResponse;
import com.sewlect.identity.dto.ChangePasswordRequest;
import com.sewlect.identity.dto.DeleteAccountRequest;
import com.sewlect.identity.service.AccountService;
import com.sewlect.identity.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/users/me")
@AllArgsConstructor
@Tag(name = "Account", description = "The caller's own account: identity, onboarding state, credentials and deletion")
public class AccountController {

    private final AuthService authService;
    private final AccountService accountService;

    @Operation(summary = "Get the caller's account identity and onboarding state, so a client can route between onboarding and the feed at launch",
            description = "profileComplete is true once sex is set, stylesChosen once at least one style tag is chosen, "
                    + "frontPhotoUploaded once a FRONT body photo is confirmed.")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The caller's account")
    @GetMapping
    public ResponseEntity<AccountResponse> getAccount(@AuthenticationPrincipal Jwt jwt) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(accountService.getAccount(userId));
    }

    @Operation(summary = "Change the caller's password; revokes every refresh token and returns a fresh token pair for this device",
            description = "A wrong current password, or a new password equal to the current one, returns 400 rather than 401. "
                    + "Access tokens already issued to other devices stay valid until they expire.")
    @StandardApiErrors
    @ApiResponse(responseCode = "429",
            description = "The caller's password-change attempt budget is exhausted",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @ApiResponse(responseCode = "200", description = "The password was changed and a new token pair issued")
    @PostMapping("/password")
    public ResponseEntity<AuthResponse> changePassword(@AuthenticationPrincipal Jwt jwt,
                                                       @Valid @RequestBody ChangePasswordRequest request) {
        UUID userId = UUID.fromString(jwt.getSubject());
        return ResponseEntity.ok(authService.changePassword(userId, request));
    }

    @Operation(summary = "Permanently delete the caller's account, every row it owns and its stored body photos and try-on renders",
            description = "A wrong password returns 400 rather than 401. Shares the password-change attempt budget. "
                    + "Shared outfits stay. Access tokens already issued stay valid until they expire.")
    @StandardApiErrors
    @ApiResponse(responseCode = "204", description = "The account was deleted")
    @ApiResponse(responseCode = "429",
            description = "The caller's password attempt budget is exhausted",
            content = @Content(mediaType = "application/json",
                    schema = @Schema(implementation = ErrorResponse.class)))
    @DeleteMapping
    public ResponseEntity<Void> deleteAccount(@AuthenticationPrincipal Jwt jwt,
                                              @Valid @RequestBody DeleteAccountRequest request) {
        UUID userId = UUID.fromString(jwt.getSubject());
        accountService.deleteAccount(userId, request.password());
        return ResponseEntity.noContent().build();
    }
}
