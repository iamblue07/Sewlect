package com.sewlect.share.controller;

import com.sewlect.common.exception.ResourceNotFoundException;
import com.sewlect.outfit.service.PublicOutfitQueryService;
import com.sewlect.share.service.SharePageService;
import com.sewlect.share.support.SharePageRateLimitRejectionWriter;
import com.sewlect.share.support.SharePageRenderer;
import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.hamcrest.Matchers.allOf;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;

@WebMvcTest(SharePageController.class)
@Import({WebSliceTestConfig.class, SharePageService.class, SharePageRenderer.class,
        SharePageRateLimitRejectionWriter.class})
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "share.store-url=https://play.google.com/store/apps/details?id=com.sewlect.app"
})
class SharePageStoreLinkTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private PublicOutfitQueryService publicOutfitQueryService;

    @Test
    void configuredStoreUrl_showsGetSewlectInsteadOfTheComingSoonLine() throws Exception {
        when(publicOutfitQueryService.getPublicView(any())).thenThrow(new ResourceNotFoundException("gone"));

        mockMvc.perform(get("/o/{id}", UUID.randomUUID()))
                .andExpect(content().string(allOf(
                        containsString("href=\"https://play.google.com/store/apps/details?id=com.sewlect.app\""),
                        containsString("Get Sewlect</a>"),
                        not(containsString("coming to Google Play")))));
    }
}
