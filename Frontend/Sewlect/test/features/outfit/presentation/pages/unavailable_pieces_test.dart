import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/widgets/pieces_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_outfit_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeOutfitRepository outfits;

  const sheetMotion = Duration(seconds: 1);

  Outfit withUnavailableTop() {
    final base = testOutfit('o1', roles: fourPieces);
    return base.copyWith(
      items: [
        for (final item in base.items)
          if (item.role == GarmentRole.top)
            item.copyWith(available: false)
          else
            item,
      ],
    );
  }

  setUp(() => outfits = FakeOutfitRepository());

  Future<void> pumpOverview(WidgetTester tester, Outfit outfit) async {
    usePhoneView(tester);
    final container = await testContainer(outfits: outfits);
    await tester.pumpWidget(
      pageHarness(
        container,
        OutfitOverviewPage(
          outfitId: 'o1',
          outfit: outfit,
          onBack: () {},
          onAdjust: (_) {},
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Future<void> pumpEditor(WidgetTester tester, Outfit outfit) async {
    usePhoneView(tester);
    final container = await testContainer(outfits: outfits);
    await tester.pumpWidget(
      pageHarness(
        container,
        OutfitPage(
          outfitId: 'o1',
          outfit: outfit,
          onBack: () {},
          onReplace: (_, {onlyFrom}) {},
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder chipIn(Type type) => find.descendant(
    of: find.byType(type),
    matching: find.text(testL10n.outfitPieceUnavailable),
  );

  group('overview', () {
    testWidgets('an unavailable piece says so', (tester) async {
      await pumpOverview(tester, withUnavailableTop());

      expect(chipIn(PiecesSection), findsOneWidget);
    });

    testWidgets('available pieces carry no chip', (tester) async {
      await pumpOverview(tester, testOutfit('o1', roles: fourPieces));

      expect(find.text(testL10n.outfitPieceUnavailable), findsNothing);
    });

    testWidgets('golden: no longer available', tags: goldenTag, (tester) async {
      await pumpOverview(tester, withUnavailableTop());
      await tester.ensureVisible(find.byType(PiecesSection));
      await settleAssets(tester);

      await expectScreenGolden('outfit_piece_unavailable');
    });
  });

  group('editor', () {
    setUp(() {
      outfits.railsHandler = (id) async {
        final rails = testRails(id, roles: fourPieces);
        return rails.copyWith(
          rails: [
            for (final rail in rails.rails)
              if (rail.role == GarmentRole.top)
                rail.copyWith(current: rail.current!.copyWith(available: false))
              else
                rail,
          ],
        );
      };
    });

    testWidgets(
      'an unavailable current piece stays on its rail with the chip',
      (tester) async {
        await pumpEditor(tester, withUnavailableTop());

        final tiles = find.byWidgetPredicate(
          (widget) => widget is RailTile && widget.unavailableLabel != null,
        );
        expect(tiles, findsOneWidget);
        expect(find.text(testL10n.outfitPieceUnavailable), findsOneWidget);
        expect(
          find.descendant(
            of: tiles,
            matching: find.text(testL10n.outfitOnLook),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('opening it shows the chip and no action', (tester) async {
      await pumpEditor(tester, withUnavailableTop());
      final tile = find.byWidgetPredicate(
        (widget) => widget is RailTile && widget.unavailableLabel != null,
      );
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(chipIn(SewlectSheet), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsNothing);
    });

    testWidgets('an alternative that left the catalog cannot be swapped in', (
      tester,
    ) async {
      outfits.productHandler = (id) async =>
          testProductDetail(id).copyWith(available: false);
      await pumpEditor(tester, testOutfit('o1', roles: fourPieces));
      final tile = find.byType(RailTile).at(1);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(chipIn(SewlectSheet), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsNothing);
    });

    testWidgets('an available alternative still offers Swap in', (
      tester,
    ) async {
      await pumpEditor(tester, testOutfit('o1', roles: fourPieces));
      final tile = find.byType(RailTile).at(1);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(find.text(testL10n.outfitSwapIn), findsOneWidget);
      expect(chipIn(SewlectSheet), findsNothing);
    });
  });
}
