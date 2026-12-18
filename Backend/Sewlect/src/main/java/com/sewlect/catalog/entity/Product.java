package com.sewlect.catalog.entity;

import com.sewlect.catalog.support.HttpsImageUrlConverter;
import com.sewlect.common.persistence.AuditableEntity;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;
import org.hibernate.annotations.Array;
import org.hibernate.annotations.DynamicUpdate;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@DynamicUpdate
@SuperBuilder
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Table(name = "products")
public class Product extends AuditableEntity {

    public static final int TEXT_EMBEDDING_DIMENSIONS = 2000;

    @Column(nullable = false)
    private String externalId;
    private String gender;
    private String masterCategory;
    private String subCategory;
    private String articleType;
    private String baseColour;
    private String season;
    private Integer year;
    private String usage;
    private String productDisplayName;

    @Convert(converter = HttpsImageUrlConverter.class)
    private String imageUrl;

    private String fit;
    private String silhouette;
    private String pattern;
    private String materialGuess;
    private String formality;
    private String description;
    private BigDecimal basePrice;
    private String currency;
    private String occasion;
    private String primaryColor;
    private String secondaryColor;
    private String layeringRole;

    @Enumerated(EnumType.STRING)
    private GarmentRole garmentRole;

    @JdbcTypeCode(SqlTypes.VECTOR)
    @Array(length = TEXT_EMBEDDING_DIMENSIONS)
    private float[] textEmbedding;

    private LocalDateTime retiredAt;

    private UUID retiredBy;

    @Column(nullable = true)
    private LocalDateTime auditedAt;

    @Enumerated(EnumType.STRING)
    private Warmth warmth;

    @Enumerated(EnumType.STRING)
    private FormalityLevel formalityLevel;

    @Enumerated(EnumType.STRING)
    private Tradition tradition;

    @Enumerated(EnumType.STRING)
    private PatternLevel patternLevel;

    @Enumerated(EnumType.STRING)
    private LayerType layerType;

    @Enumerated(EnumType.STRING)
    private GarmentLength garmentLength;

    private LocalDateTime wearProfiledAt;

    @JdbcTypeCode(SqlTypes.JSON)
    private String wearProfileMeta;

    public boolean isRetired() {
        return retiredAt != null;
    }

}
