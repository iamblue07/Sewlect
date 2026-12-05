package com.sewlect.share.controller;

import com.sewlect.share.dto.AssetLinkStatement;
import com.sewlect.share.properties.ShareProperties;
import io.swagger.v3.oas.annotations.Hidden;
import lombok.AllArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Hidden
@RestController
@AllArgsConstructor
public class AssetLinksController {

    private static final String HANDLE_ALL_URLS = "delegate_permission/common.handle_all_urls";
    private static final String ANDROID_NAMESPACE = "android_app";

    private final ShareProperties properties;

    @GetMapping(path = "/.well-known/assetlinks.json", produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<List<AssetLinkStatement>> assetLinks() {
        ShareProperties.Android android = properties.android();
        List<String> fingerprints = android.sha256Fingerprints().stream()
                .map(String::strip)
                .filter(fingerprint -> !fingerprint.isEmpty())
                .toList();
        if (fingerprints.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(List.of(new AssetLinkStatement(
                List.of(HANDLE_ALL_URLS),
                new AssetLinkStatement.Target(ANDROID_NAMESPACE, android.packageName(), fingerprints))));
    }
}
