package com.sewlect.share.controller;

import com.sewlect.support.WebSliceTestConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.head;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(AssetLinksController.class)
@Import(WebSliceTestConfig.class)
@TestPropertySource(properties = {
        WebSliceTestConfig.JWT_SECRET_PROPERTY,
        WebSliceTestConfig.JWT_ACCESS_EXPIRATION_PROPERTY,
        WebSliceTestConfig.JWT_REFRESH_EXPIRATION_PROPERTY,
        WebSliceTestConfig.SUBJECT_HASH_SECRET_PROPERTY,
        "share.android.sha256-fingerprints="
})
class AssetLinksUnconfiguredTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void assetLinks_withoutFingerprints_returns404() throws Exception {
        mockMvc.perform(get("/.well-known/assetlinks.json")).andExpect(status().isNotFound());
    }

    @Test
    void head_withoutFingerprints_returns404() throws Exception {
        mockMvc.perform(head("/.well-known/assetlinks.json")).andExpect(status().isNotFound());
    }
}
