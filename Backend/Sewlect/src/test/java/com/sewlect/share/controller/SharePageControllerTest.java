package com.sewlect.share.controller;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.dto.PublicOutfitItemResponse;
import com.sewlect.outfit.dto.PublicOutfitResponse;
import com.sewlect.outfit.service.PublicOutfitQueryService;
import com.sewlect.share.service.SharePageService;
import com.sewlect.share.support.SharePageRateLimitRejectionWriter;
import com.sewlect.share.support.SharePageRenderer;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.allOf;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.head;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(SharePageController.class)
@Import({WebSliceTestConfig.class, SharePageService.class, SharePageRenderer.class,
        SharePageRateLimitRejectionWriter.class})
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "share.base-url=https://share.sewlect.test/"
})
class SharePageControllerTest {

    private static final String ANDROID_AGENT = "Mozilla/5.0 (Linux; Android 16) Chrome/140 Mobile";
    private static final String DESKTOP_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/140";

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private PublicOutfitQueryService publicOutfitQueryService;

    @Test
    void outfit_rendersTitleTotalPiecesLikesAndPreviewTags() throws Exception {
        UUID id = UUID.randomUUID();
        stub(id, 12L,
                item("Canvas Sneaker", "59.50", GarmentRole.FOOTWEAR, "https://img.test/shoe.jpg"),
                item("Slim Jeans", "49", GarmentRole.BOTTOM, "https://img.test/jeans.jpg"),
                item("Linen Tee", "29.50", GarmentRole.TOP, "https://img.test/tee.jpg"));
        String url = "https://share.sewlect.test/o/" + id;

        mockMvc.perform(get("/o/{id}", id).with(fromIp("198.51.100.1")))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith("text/html"))
                .andExpect(content().string(allOf(
                        containsString("<title>An outfit on Sewlect · €138</title>"),
                        containsString("property=\"og:title\" content=\"An outfit on Sewlect · €138\""),
                        containsString("property=\"og:description\" content=\"Linen Tee, Slim Jeans, Canvas Sneaker\""),
                        containsString("property=\"og:image\" content=\"https://img.test/tee.jpg\""),
                        containsString("property=\"og:url\" content=\"" + url + "\""),
                        containsString("property=\"og:type\" content=\"website\""),
                        containsString("property=\"og:site_name\" content=\"Sewlect\""),
                        containsString("name=\"twitter:card\" content=\"summary_large_image\""),
                        containsString("name=\"robots\" content=\"noindex\""),
                        containsString("alt=\"Linen Tee\""),
                        containsString("<span class=\"slot\">Shoes</span>"),
                        containsString("€59.50"),
                        containsString(">12 likes</p>"),
                        containsString("grid grid-3"),
                        containsString("Sewlect is coming to Google Play."),
                        not(containsString("Get Sewlect</a>")),
                        not(containsString("<script")))));
    }

    @Test
    void outfit_oneLikeIsSingularAndNoLikesShowNothing() throws Exception {
        UUID liked = UUID.randomUUID();
        UUID unliked = UUID.randomUUID();
        stub(liked, 1L, item("Tee", "10", GarmentRole.TOP, null));
        stub(unliked, 0L, item("Tee", "10", GarmentRole.TOP, null));

        mockMvc.perform(get("/o/{id}", liked).with(fromIp("198.51.100.2")))
                .andExpect(content().string(containsString(">1 like</p>")));
        mockMvc.perform(get("/o/{id}", unliked).with(fromIp("198.51.100.2")))
                .andExpect(content().string(not(containsString("class=\"likes\""))));
    }

    @Test
    void outfit_previewImageIsTheFullBodyPieceElseTheFirstWithAnImage() throws Exception {
        UUID dress = UUID.randomUUID();
        UUID neither = UUID.randomUUID();
        stub(dress, 0L,
                item("Coat", "90", GarmentRole.OUTERWEAR, "https://img.test/coat.jpg"),
                item("Dress", "60", GarmentRole.FULL_BODY, "https://img.test/dress.jpg"));
        stub(neither, 0L,
                item("Boot", "80", GarmentRole.FOOTWEAR, "https://img.test/boot.jpg"),
                item("Coat", "90", GarmentRole.OUTERWEAR, "https://img.test/coat.jpg"));

        mockMvc.perform(get("/o/{id}", dress).with(fromIp("198.51.100.3")))
                .andExpect(content().string(containsString(
                        "property=\"og:image\" content=\"https://img.test/dress.jpg\"")));
        mockMvc.perform(get("/o/{id}", neither).with(fromIp("198.51.100.3")))
                .andExpect(content().string(containsString(
                        "property=\"og:image\" content=\"https://img.test/coat.jpg\"")));
    }

    @Test
    void outfit_longDescriptionIsCutOnAWordBoundary() throws Exception {
        UUID id = UUID.randomUUID();
        String name = "Extraordinarily Comfortable Everyday Cotton Crewneck";
        stub(id, 0L,
                item(name, "1", GarmentRole.TOP, null),
                item(name, "1", GarmentRole.BOTTOM, null),
                item(name, "1", GarmentRole.FOOTWEAR, null));

        String html = mockMvc.perform(get("/o/{id}", id).with(fromIp("198.51.100.4")))
                .andReturn().getResponse().getContentAsString();

        String marker = "property=\"og:description\" content=\"";
        int start = html.indexOf(marker) + marker.length();
        String description = html.substring(start, html.indexOf('"', start));
        assertThat(description).hasSizeLessThanOrEqualTo(151).endsWith("Everyday…");
    }

    @Test
    void outfit_offersOpenInSewlectToAndroidOnlyAsAnIntentLink() throws Exception {
        UUID id = UUID.randomUUID();
        stub(id, 0L, item("Tee", "10", GarmentRole.TOP, null));

        mockMvc.perform(get("/o/{id}", id).header(HttpHeaders.USER_AGENT, ANDROID_AGENT).with(fromIp("198.51.100.5")))
                .andExpect(header().stringValues(HttpHeaders.VARY, org.hamcrest.Matchers.hasItem("User-Agent")))
                .andExpect(content().string(containsString(
                        "href=\"intent://share.sewlect.test/o/" + id + "#Intent;scheme=https;package=com.sewlect.app;"
                                + "S.browser_fallback_url=https%3A%2F%2Fshare.sewlect.test%2Fo%2F" + id + ";end\"")));
        mockMvc.perform(get("/o/{id}", id).header(HttpHeaders.USER_AGENT, DESKTOP_AGENT).with(fromIp("198.51.100.5")))
                .andExpect(content().string(not(containsString("Open in Sewlect"))));
    }

    @Test
    void outfit_carriesCacheAndSecurityHeaders() throws Exception {
        UUID id = UUID.randomUUID();
        stub(id, 0L, item("Tee", "10", GarmentRole.TOP, null));

        mockMvc.perform(get("/o/{id}", id).with(fromIp("198.51.100.6")))
                .andExpect(header().string(HttpHeaders.CACHE_CONTROL, "max-age=300, public"))
                .andExpect(header().string("Content-Security-Policy", allOf(
                        containsString("default-src 'none'"),
                        containsString("style-src 'self'"),
                        containsString("font-src 'self'"),
                        containsString("img-src 'self' https:"),
                        not(containsString("script-src")))))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"))
                .andExpect(header().string("Referrer-Policy", "strict-origin-when-cross-origin"))
                .andExpect(header().doesNotExist(HttpHeaders.SET_COOKIE));
    }

    @Test
    void outfit_unknownMalformedAndDeeperPaths_return404Html() throws Exception {
        UUID unknown = UUID.randomUUID();
        when(publicOutfitQueryService.getPublicView(unknown))
                .thenThrow(new ResourceNotFoundException("Outfit not found: " + unknown));

        for (String path : List.of("/o/" + unknown, "/o/not-a-uuid", "/o/a/b")) {
            mockMvc.perform(get(path).with(fromIp("198.51.100.7")))
                    .andExpect(status().isNotFound())
                    .andExpect(content().contentTypeCompatibleWith("text/html"))
                    .andExpect(header().string(HttpHeaders.CACHE_CONTROL, "no-store"))
                    .andExpect(content().string(allOf(
                            containsString("This outfit isn&#39;t available"),
                            containsString("Sewlect is coming to Google Play."),
                            containsString("name=\"robots\" content=\"noindex\""))));
        }
    }

    @Test
    void outfit_unexpectedFailure_returnsAPlain500PageWithoutDetails() throws Exception {
        when(publicOutfitQueryService.getPublicView(any())).thenThrow(new IllegalStateException("secret detail"));

        mockMvc.perform(get("/o/{id}", UUID.randomUUID()).with(fromIp("198.51.100.8")))
                .andExpect(status().isInternalServerError())
                .andExpect(content().contentTypeCompatibleWith("text/html"))
                .andExpect(header().string(HttpHeaders.CACHE_CONTROL, "no-store"))
                .andExpect(content().string(allOf(
                        containsString("Something went wrong"),
                        not(containsString("secret detail")))));
    }

    @Test
    void outfit_sixtyFirstCallFromOneIp_returns429Html() throws Exception {
        UUID id = UUID.randomUUID();
        stub(id, 0L, item("Tee", "10", GarmentRole.TOP, null));
        RequestPostProcessor sameIp = fromIp("198.51.100.9");

        for (int i = 0; i < 60; i++) {
            mockMvc.perform(get("/o/{id}", id).with(sameIp)).andExpect(status().isOk());
        }

        mockMvc.perform(get("/o/{id}", id).with(sameIp))
                .andExpect(status().isTooManyRequests())
                .andExpect(content().contentTypeCompatibleWith("text/html"))
                .andExpect(header().string(HttpHeaders.CACHE_CONTROL, "no-store"))
                .andExpect(content().string(containsString("Too many requests. Try again in a minute.")));
    }

    @Test
    void shareAssets_areServedWithoutAuthenticationAndCached() throws Exception {
        mockMvc.perform(get("/share/share.css"))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.CACHE_CONTROL, "max-age=86400, public"));
        mockMvc.perform(get("/share/mark.svg")).andExpect(status().isOk());
    }

    @Test
    void otherPathsStillRequireAuthentication() throws Exception {
        mockMvc.perform(get("/api/v1/outfits/{id}", UUID.randomUUID())).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/anything-else")).andExpect(status().isUnauthorized());
    }

    @Test
    void head_existingOutfit_returns200WithTheGetContentType() throws Exception {
        UUID id = UUID.randomUUID();
        stub(id, 0L, item("Tee", "10", GarmentRole.TOP, null));
        String getContentType = mockMvc.perform(get("/o/{id}", id).with(fromIp("198.51.100.20")))
                .andReturn().getResponse().getContentType();

        mockMvc.perform(head("/o/{id}", id).with(fromIp("198.51.100.20")))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.CONTENT_TYPE, getContentType));
    }

    @Test
    void head_unknownOutfit_returns404() throws Exception {
        UUID unknown = UUID.randomUUID();
        when(publicOutfitQueryService.getPublicView(unknown))
                .thenThrow(new ResourceNotFoundException("Outfit not found: " + unknown));

        mockMvc.perform(head("/o/{id}", unknown).with(fromIp("198.51.100.21")))
                .andExpect(status().isNotFound());
    }

    @Test
    void post_toSharePage_stillRequiresAuthentication() throws Exception {
        mockMvc.perform(post("/o/{id}", UUID.randomUUID()).with(fromIp("198.51.100.22")))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void outfit_marksRetiredPiecesAsNoLongerAvailable() throws Exception {
        UUID id = UUID.randomUUID();
        PublicOutfitItemResponse retired = new PublicOutfitItemResponse(UUID.randomUUID(), "Old Scarf",
                "https://img.test/scarf.jpg", new BigDecimal("15"), GarmentRole.ACCESSORY, false);
        stub(id, 0L, item("Linen Tee", "29.50", GarmentRole.TOP, "https://img.test/tee.jpg"), retired);

        mockMvc.perform(get("/o/{id}", id).with(fromIp("198.51.100.30")))
                .andExpect(status().isOk())
                .andExpect(content().string(allOf(
                        containsString("is-unavailable"),
                        containsString("No longer available"))));
    }

    private void stub(UUID id, long likes, PublicOutfitItemResponse... items) {
        BigDecimal total = List.of(items).stream()
                .map(PublicOutfitItemResponse::basePrice)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        when(publicOutfitQueryService.getPublicView(id))
                .thenReturn(new PublicOutfitResponse(id, total, likes, List.of(items)));
    }

    private static PublicOutfitItemResponse item(String name, String price, GarmentRole slot, String imageUrl) {
        return new PublicOutfitItemResponse(UUID.randomUUID(), name, imageUrl, new BigDecimal(price), slot, true);
    }

    private static RequestPostProcessor fromIp(String ip) {
        return request -> {
            request.setRemoteAddr(ip);
            return request;
        };
    }
}
