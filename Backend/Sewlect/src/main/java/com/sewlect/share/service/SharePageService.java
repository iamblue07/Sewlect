package com.sewlect.share.service;

import com.sewlect.catalog.properties.CatalogProperties;
import com.sewlect.common.taxonomy.enums.GarmentRole;
import com.sewlect.outfit.dto.PublicOutfitItemResponse;
import com.sewlect.outfit.dto.PublicOutfitResponse;
import com.sewlect.outfit.service.PublicOutfitQueryService;
import com.sewlect.share.domain.SharedOutfitPage;
import com.sewlect.share.domain.SharedPiece;
import com.sewlect.share.properties.ShareProperties;
import com.sewlect.share.support.SharePriceFormatter;
import lombok.AllArgsConstructor;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
@AllArgsConstructor
@EnableConfigurationProperties(CatalogProperties.class)
public class SharePageService {

    private static final List<GarmentRole> HEAD_TO_TOE = List.of(
            GarmentRole.OUTERWEAR,
            GarmentRole.TOP,
            GarmentRole.FULL_BODY,
            GarmentRole.BOTTOM,
            GarmentRole.FOOTWEAR,
            GarmentRole.ACCESSORY);

    private static final String TITLE_PREFIX = "An outfit on Sewlect · ";
    private static final String UNNAMED_PIECE = "Piece";
    private static final String ELLIPSIS = "…";

    private final PublicOutfitQueryService publicOutfitQueryService;
    private final ShareProperties properties;
    private final CatalogProperties catalogProperties;

    public SharedOutfitPage getPage(UUID outfitId, String requestOrigin, boolean android) {
        PublicOutfitResponse outfit = publicOutfitQueryService.getPublicView(outfitId);
        List<PublicOutfitItemResponse> items = outfit.items().stream()
                .sorted(Comparator.comparingInt(item -> HEAD_TO_TOE.indexOf(item.slot())))
                .toList();
        List<SharedPiece> pieces = items.stream().map(this::toPiece).toList();
        String total = SharePriceFormatter.format(outfit.totalPrice(), catalogProperties.currencySymbol());
        String canonicalUrl = canonicalUrl(outfitId, requestOrigin);

        return new SharedOutfitPage(
                TITLE_PREFIX + total,
                describe(pieces),
                canonicalUrl,
                previewImage(items),
                total,
                likes(outfit.likeCount()),
                pieces,
                android ? openInAppUrl(canonicalUrl) : null);
    }

    private SharedPiece toPiece(PublicOutfitItemResponse item) {
        return new SharedPiece(
                label(item.slot()),
                Objects.requireNonNullElse(item.productDisplayName(), UNNAMED_PIECE),
                item.imageUrl(),
                SharePriceFormatter.format(item.basePrice(), catalogProperties.currencySymbol()),
                item.available());
    }

    private static String label(GarmentRole slot) {
        return switch (slot) {
            case OUTERWEAR -> "Outerwear";
            case TOP -> "Top";
            case FULL_BODY -> "Dress";
            case BOTTOM -> "Bottom";
            case FOOTWEAR -> "Shoes";
            case ACCESSORY -> "Accessory";
        };
    }

    private String canonicalUrl(UUID outfitId, String requestOrigin) {
        String base = properties.baseUrl().isBlank() ? requestOrigin : properties.baseUrl().strip();
        String trimmed = base.endsWith("/") ? base.substring(0, base.length() - 1) : base;
        return trimmed + "/o/" + outfitId;
    }

    private String describe(List<SharedPiece> pieces) {
        int limit = properties.descriptionLimit();
        String names = pieces.stream().map(SharedPiece::name).collect(Collectors.joining(", "));
        if (names.length() <= limit) {
            return names;
        }
        String head = names.substring(0, limit + 1);
        int lastSpace = head.lastIndexOf(' ');
        String cut = lastSpace > 0 ? head.substring(0, lastSpace) : head.substring(0, limit);
        return (cut.endsWith(",") ? cut.substring(0, cut.length() - 1) : cut) + ELLIPSIS;
    }

    private static @Nullable String previewImage(List<PublicOutfitItemResponse> items) {
        Stream<PublicOutfitItemResponse> leading = items.stream()
                .filter(item -> item.slot() == GarmentRole.TOP || item.slot() == GarmentRole.FULL_BODY);
        return Stream.concat(leading, items.stream())
                .map(PublicOutfitItemResponse::imageUrl)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(null);
    }

    private static @Nullable String likes(long count) {
        if (count <= 0) {
            return null;
        }
        return count == 1 ? "1 like" : count + " likes";
    }

    private String openInAppUrl(String canonicalUrl) {
        URI uri = URI.create(canonicalUrl);
        return "intent://" + uri.getRawAuthority() + uri.getRawPath()
                + "#Intent;scheme=" + uri.getScheme()
                + ";package=" + properties.android().packageName()
                + ";S.browser_fallback_url=" + URLEncoder.encode(canonicalUrl, StandardCharsets.UTF_8)
                + ";end";
    }
}
