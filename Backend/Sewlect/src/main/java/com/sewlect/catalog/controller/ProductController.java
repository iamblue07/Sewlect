package com.sewlect.catalog.controller;

import com.sewlect.catalog.dto.ProductDetailResponse;
import com.sewlect.catalog.service.ProductQueryService;
import com.sewlect.common.openapi.annotation.StandardApiErrors;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.AllArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/products")
@AllArgsConstructor
@Tag(name = "Products", description = "Read-only catalog lookups for a single garment")
public class ProductController {

    private final ProductQueryService productQueryService;

    @Operation(summary = "Get one product with its enriched attributes and style tags; the embedding is never exposed")
    @StandardApiErrors
    @ApiResponse(responseCode = "200", description = "The product with its attributes and style tags")
    @GetMapping("/{productId}")
    public ResponseEntity<ProductDetailResponse> getProduct(@PathVariable UUID productId) {
        return ResponseEntity.ok(productQueryService.findDetail(productId));
    }
}
