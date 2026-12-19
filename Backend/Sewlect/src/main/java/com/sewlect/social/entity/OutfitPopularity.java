package com.sewlect.social.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Getter
@NoArgsConstructor
@Table(name = "outfit_popularity")
public class OutfitPopularity {

    @Id
    private UUID outfitId;

    @Column(nullable = false)
    private int likesTotal;

    @Column(nullable = false)
    private int likesRecent;

    @Column(nullable = false)
    private LocalDateTime refreshedAt;
}
