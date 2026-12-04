import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/domain/models/score_breakdown.dart';
import 'package:sewlect/features/social/social.dart';

part 'outfit.freezed.dart';

@freezed
abstract class Outfit with _$Outfit {
  const factory({
    required String outfitId,
    required ScoreBreakdown score,
    required double totalPrice,
    required List<OutfitItem> items,
    required Engagement engagement,
  }) = _Outfit;

  const new _();

  List<OutfitItem> get itemsHeadToToe => [
    for (final role in GarmentRole.values)
      for (final item in items)
        if (item.role == role) item,
  ];

  int? get matchPercent => switch (score.finalScore) {
    final score? => (score * 100).round(),
    null => null,
  };
}
