package com.sewlect.catalog.service;

import com.sewlect.catalog.domain.ProductEnrichmentResult;
import com.sewlect.catalog.entity.Product;
import com.sewlect.common.ai.enums.PromptName;
import com.sewlect.common.ai.support.PromptTemplates;
import com.sewlect.common.exception.ExternalServiceException;
import com.sewlect.common.logging.enums.ExternalCallOutcome;
import com.sewlect.common.logging.support.ExternalCallLogger;
import com.sewlect.common.taxonomy.entity.StyleTag;
import com.sewlect.common.taxonomy.repository.StyleTagRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.ollama.OllamaChatModel;
import org.springframework.ai.ollama.api.OllamaChatOptions;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.stereotype.Service;
import org.springframework.util.MimeTypeUtils;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.URI;
import java.util.Map;
import java.util.stream.Collectors;

@Slf4j
@Service
@ConditionalOnProperty(name = "spring.ai.model.chat", havingValue = "ollama", matchIfMissing = true)
public class OllamaEnrichmentService implements EnrichmentService {

    private static final String PROVIDER = "ollama-local";
    private static final String PROVIDER_DATASET_CDN = "dataset-cdn";
    private static final String OPERATION_ENRICH = "enrich-product";
    private static final String OPERATION_DOWNLOAD_IMAGE = "download-product-image";

    private final RestClient productImageRestClient;
    private final OllamaChatModel ollamaChatModel;
    private final StyleTagRepository styleTagRepository;
    private final ExternalCallLogger externalCallLogger;
    private final PromptTemplates promptTemplates;

    public OllamaEnrichmentService(@Qualifier("productImageRestClient") RestClient productImageRestClient,
                                   OllamaChatModel ollamaChatModel, StyleTagRepository styleTagRepository,
                                   ExternalCallLogger externalCallLogger, PromptTemplates promptTemplates) {
        this.productImageRestClient = productImageRestClient;
        this.ollamaChatModel = ollamaChatModel;
        this.styleTagRepository = styleTagRepository;
        this.externalCallLogger = externalCallLogger;
        this.promptTemplates = promptTemplates;
    }

    @Override
    public ProductEnrichmentResult enrich(Product product) {
        byte[] imageBytes = downloadImage(product.getImageUrl());
        String allowedStyleTags = styleTagRepository.findAll().stream()
                .map(StyleTag::getName)
                .collect(Collectors.joining(", "));

        long startedAt = System.nanoTime();
        ProductEnrichmentResult result;
        try {
            result = ChatClient.create(ollamaChatModel).prompt()
                    .options(OllamaChatOptions.builder().disableThinking())
                    .user(user -> user
                            .text(buildPrompt(product, allowedStyleTags))
                            .media(MimeTypeUtils.IMAGE_JPEG, new ByteArrayResource(imageBytes)))
                    .call()
                    .entity(ProductEnrichmentResult.class);
        } catch (RuntimeException e) {
            externalCallLogger.logCall(PROVIDER, OPERATION_ENRICH, ExternalCallLogger.elapsedMillisSince(startedAt),
                    ExternalCallOutcome.PERMANENT_FAILURE);
            throw new ExternalServiceException(
                    "Ollama enrichment call failed for product " + product.getId() + ": " + e.getMessage());
        }

        externalCallLogger.logCall(PROVIDER, OPERATION_ENRICH, ExternalCallLogger.elapsedMillisSince(startedAt), ExternalCallOutcome.SUCCESS);
        return result;
    }

    private String buildPrompt(Product product, String allowedStyleTags) {
        return promptTemplates.render(PromptName.CATALOG_ENRICHMENT, Map.of(
                "name", String.valueOf(product.getProductDisplayName()),
                "masterCategory", String.valueOf(product.getMasterCategory()),
                "subCategory", String.valueOf(product.getSubCategory()),
                "articleType", String.valueOf(product.getArticleType()),
                "styleTags", allowedStyleTags));
    }

    private byte[] downloadImage(String imageUrl) {
        long startedAt = System.nanoTime();
        try {
            DownloadedImage image = productImageRestClient.get()
                    .uri(URI.create(imageUrl))
                    .exchange((request, response) -> new DownloadedImage(response.getStatusCode().value(),
                            response.getBody().readAllBytes()));

            if (image.status() != 200) {
                logDownload(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
                throw new ExternalServiceException(
                        "Failed to download product image, HTTP " + image.status() + ": " + imageUrl);
            }

            logDownload(startedAt, ExternalCallOutcome.SUCCESS);
            return image.bytes();
        } catch (RestClientException e) {
            if (Thread.currentThread().isInterrupted()) {
                logDownload(startedAt, ExternalCallOutcome.PERMANENT_FAILURE);
                throw new ExternalServiceException("Interrupted while downloading product image: " + imageUrl);
            }
            logDownload(startedAt, ExternalCallOutcome.RETRYABLE_FAILURE);
            throw new ExternalServiceException(
                    "Failed to download product image " + imageUrl + ": " + e.getMostSpecificCause().getMessage());
        }
    }

    private void logDownload(long startedAt, ExternalCallOutcome outcome) {
        externalCallLogger.logCall(PROVIDER_DATASET_CDN, OPERATION_DOWNLOAD_IMAGE,
                ExternalCallLogger.elapsedMillisSince(startedAt), outcome);
    }

    private record DownloadedImage(int status, byte[] bytes) {
    }
}