import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_photos.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  final outfit = testOutfit('look-1', roles: fourPieces);

  Set<Object> heroTags(WidgetTester tester) => {
    for (final hero in tester.widgetList<Hero>(find.byType(Hero))) hero.tag,
  };

  testWidgets('the feed card and the overview photos fly under one tag each', (
    tester,
  ) async {
    final container = await testContainer();
    usePhoneView(tester);

    await tester.pumpWidget(
      pageHarness(
        container,
        SingleChildScrollView(
          child: OutfitCard(
            outfit: outfit,
            layout: OutfitGridLayout.hero4,
            onOpen: () {},
            onToggleLike: () {},
            onToggleSave: () {},
            onShare: () {},
          ),
        ),
      ),
    );
    final cardTags = heroTags(tester);

    await tester.pumpWidget(
      pageHarness(
        container,
        SingleChildScrollView(
          child: OutfitPhotos(outfit: outfit, onOpenPiece: (_) {}),
        ),
      ),
    );
    final overviewTags = heroTags(tester);

    expect(cardTags, hasLength(outfit.items.length));
    expect(overviewTags, cardTags);
    expect(cardTags, {
      for (final item in outfit.items)
        outfitPhotoHeroTag(outfitId: outfit.outfitId, itemId: item.itemId),
    });
  });

  testWidgets('another outfit has other tags', (tester) async {
    final other = testOutfit('look-2', roles: fourPieces);

    expect(
      {
        for (final item in outfit.items)
          outfitPhotoHeroTag(outfitId: outfit.outfitId, itemId: item.itemId),
      }.intersection({
        for (final item in other.items)
          outfitPhotoHeroTag(outfitId: other.outfitId, itemId: item.itemId),
      }),
      isEmpty,
    );
  });
}
