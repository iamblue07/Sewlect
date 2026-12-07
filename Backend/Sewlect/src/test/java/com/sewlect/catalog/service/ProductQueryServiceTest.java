package com.sewlect.catalog.service;

import com.sewlect.catalog.entity.Product;
import com.sewlect.catalog.repository.ProductRepository;
import com.sewlect.common.exception.ResourceNotFoundException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ProductQueryServiceTest {

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductStyleTagQueryService productStyleTagQueryService;

    private ProductQueryService service;

    @BeforeEach
    void setUp() {
        service = new ProductQueryService(productRepository, productStyleTagQueryService);
    }

    @Test
    void findDetail_liveProduct_isAvailable() {
        Product product = product(null);
        stub(product);

        assertThat(service.findDetail(product.getId()).available()).isTrue();
    }

    @Test
    void findDetail_retiredProduct_isStillReadableButUnavailable() {
        Product product = product(LocalDateTime.of(2026, 12, 6, 9, 0));
        stub(product);

        assertThat(service.findDetail(product.getId()).available()).isFalse();
    }

    @Test
    void findDetail_unknownProduct_isNotFound() {
        UUID id = UUID.randomUUID();
        when(productRepository.findById(id)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.findDetail(id)).isInstanceOf(ResourceNotFoundException.class);
    }

    private void stub(Product product) {
        when(productRepository.findById(product.getId())).thenReturn(Optional.of(product));
        when(productStyleTagQueryService.findStyleTagsForProduct(product.getId())).thenReturn(List.of());
    }

    private static Product product(LocalDateTime retiredAt) {
        return Product.builder().id(UUID.randomUUID()).productDisplayName("Linen shirt")
                .basePrice(new BigDecimal("39.90")).retiredAt(retiredAt).build();
    }
}
