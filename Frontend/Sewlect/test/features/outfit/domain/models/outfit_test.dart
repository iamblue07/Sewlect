import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/outfit.dart';

import '../../../../helpers/outfit_fixtures.dart';

void main() {
  List<GarmentRole> rolesOf(Outfit outfit) => [
    for (final item in outfit.itemsHeadToToe) item.role,
  ];

  group('itemsHeadToToe', () {
    test('orders a top-and-bottom outfit from head to toe', () {
      final outfit = testOutfit('a', roles: fivePieces.reversed.toList());

      expect(rolesOf(outfit), [
        GarmentRole.outerwear,
        GarmentRole.top,
        GarmentRole.bottom,
        GarmentRole.footwear,
        GarmentRole.accessory,
      ]);
    });

    test('orders a full-body outfit from head to toe', () {
      final outfit = testOutfit(
        'a',
        roles: const [
          GarmentRole.accessory,
          GarmentRole.footwear,
          GarmentRole.fullBody,
          GarmentRole.outerwear,
        ],
      );

      expect(rolesOf(outfit), [
        GarmentRole.outerwear,
        GarmentRole.fullBody,
        GarmentRole.footwear,
        GarmentRole.accessory,
      ]);
    });

    test('leaves the items list as it came', () {
      final outfit = testOutfit('a', roles: fourPieces.reversed.toList());

      expect(outfit.items.first.role, GarmentRole.footwear);
    });
  });

  group('matchPercent', () {
    ScoreBreakdown scoreOf(double? finalScore) => ScoreBreakdown(
      colorScore: 0,
      layeringScore: 0,
      structuredScore: 0,
      embeddingScore: 0,
      finalScore: finalScore,
    );

    test('is the final score times 100, rounded', () {
      expect(testOutfit('a', score: scoreOf(0.876)).matchPercent, 88);
      expect(testOutfit('a', score: scoreOf(0.8849)).matchPercent, 88);
      expect(testOutfit('a', score: scoreOf(0.5)).matchPercent, 50);
      expect(testOutfit('a', score: scoreOf(0.004)).matchPercent, 0);
      expect(testOutfit('a', score: scoreOf(1)).matchPercent, 100);
    });

    test('is null without a final score', () {
      expect(testOutfit('a', score: scoreOf(null)).matchPercent, isNull);
    });
  });
}
