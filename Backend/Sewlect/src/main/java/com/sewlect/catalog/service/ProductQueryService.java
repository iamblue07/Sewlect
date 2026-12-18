package com.sewlect.catalog.service;

import com.sewlect.catalog.dto.ProductDetailResponse;
import com.sewlect.catalog.dto.ProductStyleTagResponse;
import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.exception.ResourceNotFoundException;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@AllArgsConstructor
public class ProductQueryService {

    private final ProductRepository productRepository;
    private final ProductStyleTagQueryService productStyleTagQueryService;

    @Transactional(readOnly = true)
    public ProductDetailResponse findDetail(UUID productId) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found: " + productId));

        List<ProductStyleTagResponse> styleTags = productStyleTagQueryService.findStyleTagsForProduct(productId).stream()
                .map(tag -> new ProductStyleTagResponse(tag.getId(), tag.getName()))
                .toList();

        return new ProductDetailResponse(
                product.getId(),
                product.getProductDisplayName(),
                product.getImageUrl(),
                product.getBasePrice(),
                product.getCurrency(),
                product.getGarmentRole(),
                product.getArticleType(),
                product.getGender(),
                product.getBaseColour(),
                product.getPrimaryColor(),
                product.getSecondaryColor(),
                product.getFit(),
                product.getSilhouette(),
                product.getPattern(),
                product.getMaterialGuess(),
                product.getFormality(),
                product.getOccasion(),
                product.getSeason(),
                product.getUsage(),
                product.getDescription(),
                styleTags,
                !product.isRetired(),
                product.getWarmth(),
                product.getFormalityLevel(),
                product.getTradition(),
                product.getPatternLevel(),
                product.getLayerType(),
                product.getGarmentLength());
    }
}
