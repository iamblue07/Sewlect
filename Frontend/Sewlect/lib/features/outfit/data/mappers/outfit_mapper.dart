import 'package:sewlect/features/outfit/data/mappers/garment_role_wire.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/domain/models/score_breakdown.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

Uri? imageUriOf(String? url) => switch (url) {
  final url? when url.isNotEmpty => Uri.tryParse(url),
  _ => null,
};

extension OutfitResponseMapper on api.OutfitResponse {
  Outfit toDomain() => Outfit(
    outfitId: outfitId,
    score: compatibilityBreakdown.toDomain(),
    totalPrice: totalPrice.toDouble(),
    items: [for (final item in items) ?item.toDomain()],
    engagement: engagement.toDomain(),
  );
}

extension OutfitEngagementMapper on api.OutfitEngagement {
  Engagement toDomain() => Engagement(
    likeCount: likeCount,
    likedByViewer: likedByViewer,
    savedByViewer: savedByViewer,
  );
}

extension CompatibilityScoreBreakdownMapper on api.CompatibilityScoreBreakdown {
  ScoreBreakdown toDomain() => ScoreBreakdown(
    colorScore: colorScore.toDouble(),
    layeringScore: layeringScore.toDouble(),
    structuredScore: structuredScore.toDouble(),
    embeddingScore: embeddingScore.toDouble(),
    finalScore: finalScore?.toDouble(),
  );
}

extension OutfitItemViewMapper on api.OutfitItemView {
  OutfitItem? toDomain() {
    final role = garmentRoleFromWire(slot.toJson());
    if (role == null) {
      return null;
    }
    return OutfitItem(
      itemId: itemId,
      productId: productId,
      productName: productDisplayName,
      imageUrl: imageUriOf(imageUrl),
      basePrice: basePrice.toDouble(),
      role: role,
      removable: removable,
      available: available,
    );
  }
}
