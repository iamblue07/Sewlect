package com.sewlect.share.support;

import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;

import java.nio.charset.StandardCharsets;
import java.time.Duration;

public final class SharePageHeaders {

    private static final String CONTENT_SECURITY_POLICY = "default-src 'none'; style-src 'self'; font-src 'self'; "
            + "img-src 'self' https:; base-uri 'none'; form-action 'none'; frame-ancestors 'none'";
    private static final String REFERRER_POLICY = "strict-origin-when-cross-origin";
    private static final Duration OUTFIT_MAX_AGE = Duration.ofMinutes(5);

    private SharePageHeaders() {
    }

    public static HttpHeaders forOutfit() {
        HttpHeaders headers = common(CacheControl.maxAge(OUTFIT_MAX_AGE).cachePublic());
        headers.add(HttpHeaders.VARY, HttpHeaders.USER_AGENT);
        return headers;
    }

    public static HttpHeaders forError() {
        return common(CacheControl.noStore());
    }

    private static HttpHeaders common(CacheControl cacheControl) {
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(new MediaType(MediaType.TEXT_HTML, StandardCharsets.UTF_8));
        headers.setCacheControl(cacheControl);
        headers.set("Content-Security-Policy", CONTENT_SECURITY_POLICY);
        headers.set("X-Content-Type-Options", "nosniff");
        headers.set("Referrer-Policy", REFERRER_POLICY);
        return headers;
    }
}
