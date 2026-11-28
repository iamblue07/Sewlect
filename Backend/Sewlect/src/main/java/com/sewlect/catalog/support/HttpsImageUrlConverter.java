package com.sewlect.catalog.support;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

@Converter
public class HttpsImageUrlConverter implements AttributeConverter<String, String> {

    private static final String HTTP_PREFIX = "http://";
    private static final String HTTPS_PREFIX = "https://";

    @Override
    public String convertToDatabaseColumn(String attribute) {
        return attribute;
    }

    @Override
    public String convertToEntityAttribute(String dbData) {
        if (dbData == null || !dbData.startsWith(HTTP_PREFIX)) {
            return dbData;
        }
        return HTTPS_PREFIX + dbData.substring(HTTP_PREFIX.length());
    }
}
