package com.sewlect.outfit.entity;

import com.sewlect.common.persistence.AuditableEntity;
import com.sewlect.outfit.domain.CompatibilityScoreBreakdown;
import com.sewlect.outfit.enums.OutfitSource;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

import java.math.BigDecimal;

@Entity
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@SuperBuilder
@Table(name = "outfits")
public class Outfit extends AuditableEntity {

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private OutfitSource source;

    private BigDecimal compatibilityScore;

    @Column(nullable = false)
    private BigDecimal colorScore;

    @Column(nullable = false)
    private BigDecimal layeringScore;

    @Column(nullable = false)
    private BigDecimal structuredScore;

    @Column(nullable = false)
    private BigDecimal embeddingScore;

    private BigDecimal formalityScore;

    private BigDecimal patternScore;

    @Column(nullable = false)
    private short scoreVersion;

    @Column(nullable = false, unique = true)
    private String itemSetHash;

    public static Outfit scored(OutfitSource source, CompatibilityScoreBreakdown breakdown, String itemSetHash,
                                short scoreVersion) {
        Outfit outfit = Outfit.builder().source(source).itemSetHash(itemSetHash).build();
        outfit.applyScore(breakdown, scoreVersion);
        return outfit;
    }

    public void applyScore(CompatibilityScoreBreakdown breakdown, short version) {
        compatibilityScore = breakdown.finalScore();
        colorScore = breakdown.colorScore();
        formalityScore = breakdown.formalityScore();
        patternScore = breakdown.patternScore();
        layeringScore = breakdown.layeringScore();
        structuredScore = breakdown.structuredScore();
        embeddingScore = breakdown.embeddingScore();
        scoreVersion = version;
    }

}