package com.sewlect.share.controller;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.share.enums.SharePageError;
import com.sewlect.share.properties.ShareProperties;
import com.sewlect.share.service.SharePageService;
import com.sewlect.share.support.SharePageHeaders;
import com.sewlect.share.support.SharePageRenderer;
import io.swagger.v3.oas.annotations.Hidden;
import jakarta.servlet.http.HttpServletRequest;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.util.UUID;

@Hidden
@Controller
@AllArgsConstructor
public class SharePageController {

    private static final Logger log = LoggerFactory.getLogger(SharePageController.class);

    private final SharePageService sharePageService;
    private final SharePageRenderer renderer;
    private final ShareProperties properties;

    @GetMapping("/o/{outfitId}")
    public ResponseEntity<String> outfit(
            @PathVariable String outfitId,
            @RequestHeader(name = HttpHeaders.USER_AGENT, required = false) @Nullable String userAgent,
            HttpServletRequest request) {
        UUID id;
        try {
            id = UUID.fromString(outfitId);
        } catch (IllegalArgumentException ex) {
            return errorPage(SharePageError.NOT_FOUND);
        }
        String origin = ServletUriComponentsBuilder.fromContextPath(request).build().toUriString();
        boolean android = userAgent != null && userAgent.contains("Android");
        return ResponseEntity.ok()
                .headers(SharePageHeaders.forOutfit(properties.outfitPageMaxAge()))
                .body(renderer.outfit(sharePageService.getPage(id, origin, android)));
    }

    @GetMapping("/o/**")
    public ResponseEntity<String> unknownPath() {
        return errorPage(SharePageError.NOT_FOUND);
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<String> handleNotFound() {
        return errorPage(SharePageError.NOT_FOUND);
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<String> handleUnexpected(Exception ex) {
        log.error("Share page failed: ", ex);
        return errorPage(SharePageError.UNEXPECTED);
    }

    private ResponseEntity<String> errorPage(SharePageError error) {
        return ResponseEntity.status(error.getStatus())
                .headers(SharePageHeaders.forError())
                .body(renderer.error(error));
    }
}
