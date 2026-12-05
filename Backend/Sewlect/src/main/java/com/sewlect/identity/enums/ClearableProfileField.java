package com.sewlect.identity.enums;

import com.fasterxml.jackson.annotation.JsonProperty;

public enum ClearableProfileField {
    @JsonProperty("averageBudgetPerOutfit")
    AVERAGE_BUDGET_PER_OUTFIT("averageBudgetPerOutfit"),
    @JsonProperty("heightCm")
    HEIGHT_CM("heightCm"),
    @JsonProperty("weightKg")
    WEIGHT_KG("weightKg"),
    @JsonProperty("footLengthCm")
    FOOT_LENGTH_CM("footLengthCm"),
    @JsonProperty("birthDate")
    BIRTH_DATE("birthDate");

    private final String jsonName;

    ClearableProfileField(String jsonName) {
        this.jsonName = jsonName;
    }

    public String jsonName() {
        return jsonName;
    }
}
