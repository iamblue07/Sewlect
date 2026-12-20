package com.sewlect.common.ai.enums;

public enum PromptName {

    OUTFIT_BLUEPRINTS("outfit/blueprints"),
    OUTFIT_BLUEPRINTS_INFERRED_FILTERS("outfit/blueprints-inferred-filters"),
    OUTFIT_GENERIC_BLUEPRINTS("outfit/generic-blueprints"),
    OUTFIT_SINGLE_SLOT("outfit/single-slot"),
    OUTFIT_REQUEST_RULES("outfit/request-rules"),
    OUTFIT_BLUEPRINT_SHAPE("outfit/blueprint-shape"),
    OUTFIT_RELAXATION("outfit/relaxation"),
    OUTFIT_RULES("outfit/outfit-rules"),
    OUTFIT_BUDGET_LINE("outfit/budget-line"),
    STYLIST_SYSTEM("stylist/system"),
    STYLIST_PROFILE_BUDGET("stylist/profile-budget"),
    STYLIST_PROPOSAL_REQUEST("stylist/proposal-request"),
    CATALOG_ENRICHMENT("catalog/enrichment"),
    CATALOG_AUDIT_QUESTIONS("catalog/audit-questions"),
    CATALOG_WEAR_PROFILE_QUESTIONS("catalog/wear-profile-questions");

    private final String path;

    PromptName(String path) {
        this.path = path;
    }

    public String path() {
        return path;
    }
}
