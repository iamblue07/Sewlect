package com.sewlect.catalog.enums;

import com.sewlect.catalog.entity.Product;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import org.jspecify.annotations.Nullable;

import java.util.function.BiConsumer;
import java.util.function.Function;

public enum CatalogField {
    GENDER(Product::getGender, Product::setGender),
    ARTICLE_TYPE(Product::getArticleType, Product::setArticleType),
    BASE_COLOUR(Product::getBaseColour, Product::setBaseColour),
    USAGE(Product::getUsage, Product::setUsage),
    MASTER_CATEGORY(Product::getMasterCategory, Product::setMasterCategory),
    SUB_CATEGORY(Product::getSubCategory, Product::setSubCategory),
    GARMENT_ROLE(product -> product.getGarmentRole() != null ? product.getGarmentRole().name() : null,
            (product, value) -> product.setGarmentRole(value != null ? GarmentRole.valueOf(value) : null));

    private final Function<Product, @Nullable String> reader;
    private final BiConsumer<Product, @Nullable String> writer;

    CatalogField(Function<Product, @Nullable String> reader, BiConsumer<Product, @Nullable String> writer) {
        this.reader = reader;
        this.writer = writer;
    }

    public @Nullable String read(Product product) {
        return reader.apply(product);
    }

    public void write(Product product, @Nullable String value) {
        writer.accept(product, value);
    }
}
