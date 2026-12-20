package com.sewlect.catalog.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.common.taxonomy.repository.StyleTagRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.ai.ollama.OllamaChatModel;
import org.springframework.http.HttpStatus;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;

import java.io.IOException;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withException;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;

class OllamaEnrichmentImageDownloadTest {

    private static final String IMAGE_URL = "https://cdn.test/shirt.jpg";

    private final ExternalCallLogger externalCallLogger = mock(ExternalCallLogger.class);
    private final Product product = Product.builder().imageUrl(IMAGE_URL).build();
    private MockRestServiceServer server;
    private OllamaEnrichmentService service;

    @BeforeEach
    void setUp() {
        RestClient.Builder builder = RestClient.builder();
        server = MockRestServiceServer.bindTo(builder).build();
        service = new OllamaEnrichmentService(builder.build(), mock(OllamaChatModel.class),
                mock(StyleTagRepository.class), externalCallLogger, mock(PromptTemplates.class));
    }

    @Test
    void enrich_imageNotFound_failsNamingTheStatus() {
        server.expect(requestTo(IMAGE_URL)).andRespond(withStatus(HttpStatus.NOT_FOUND));

        assertThatThrownBy(() -> service.enrich(product))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessage("Failed to download product image, HTTP 404: " + IMAGE_URL);
        verify(externalCallLogger).logCall(eq("dataset-cdn"), eq("download-product-image"), anyLong(),
                eq(ExternalCallOutcome.PERMANENT_FAILURE));
    }

    @Test
    void enrich_imageDownloadFails_isARetryableFailureNamingTheCause() {
        server.expect(requestTo(IMAGE_URL)).andRespond(withException(new IOException("connection reset")));

        assertThatThrownBy(() -> service.enrich(product))
                .isInstanceOf(ExternalServiceException.class)
                .hasMessage("Failed to download product image " + IMAGE_URL + ": connection reset");
        verify(externalCallLogger).logCall(eq("dataset-cdn"), eq("download-product-image"), anyLong(),
                eq(ExternalCallOutcome.RETRYABLE_FAILURE));
    }
}
