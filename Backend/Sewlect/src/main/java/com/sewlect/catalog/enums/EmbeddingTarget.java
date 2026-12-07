package com.sewlect.catalog.enums;

public enum EmbeddingTarget {
    LIVE("text_embedding"),
    SHADOW("text_embedding_next");

    private final String column;

    EmbeddingTarget(String column) {
        this.column = column;
    }

    public String column() {
        return column;
    }
}
