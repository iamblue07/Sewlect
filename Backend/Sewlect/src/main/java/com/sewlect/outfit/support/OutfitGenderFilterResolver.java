package com.sewlect.outfit.support;

import com.sewlect.common.taxonomy.support.CatalogVocabulary;
import com.sewlect.identity.enums.Sex;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.Set;

@Component
public class OutfitGenderFilterResolver {

    public static final Set<String> ALL_GENDERS = Set.of(CatalogVocabulary.GENDER_MEN, CatalogVocabulary.GENDER_WOMEN,
            CatalogVocabulary.GENDER_BOYS, CatalogVocabulary.GENDER_GIRLS, CatalogVocabulary.GENDER_UNISEX);
    private static final String UNISEX = CatalogVocabulary.GENDER_UNISEX;
    private static final Map<Sex, Set<String>> GENDER_FILTERS = Map.of(
            Sex.MALE, Set.of(CatalogVocabulary.GENDER_MEN, CatalogVocabulary.GENDER_UNISEX),
            Sex.FEMALE, Set.of(CatalogVocabulary.GENDER_WOMEN, CatalogVocabulary.GENDER_UNISEX),
            Sex.OTHER, ALL_GENDERS
    );

    public Set<String> allowedGenders(Sex sex) {
        return sex == null ? ALL_GENDERS : GENDER_FILTERS.get(sex);
    }

    public Set<String> compatibleGenders(String productGender) {
        if (productGender == null || UNISEX.equals(productGender)) {
            return ALL_GENDERS;
        }
        return Set.of(productGender, UNISEX);
    }
}