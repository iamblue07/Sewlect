import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/admin/presentation/widgets/wear_facts_sheet.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_sheet.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/fake_outfit_repository.dart';
import '../../../../helpers/fake_share_sheet.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeOutfitRepository outfits;
  late FakeInteractionRepository interactions;
  late ProviderContainer container;
  late int backed;
  late List<Outfit> replaced;

  const sheetMotion = Duration(seconds: 1);
  final initial = testOutfit('o1', roles: fourPieces);

  Future<void> pumpPage(
    WidgetTester tester, {
    Outfit? outfit,
    FakeOutfitRepository? repository,
    bool disableAnimations = true,
    AccountRole? role,
    FakeAdminWearFactsRepository? wearFacts,
  }) async {
    usePhoneView(tester);
    outfits = repository ?? FakeOutfitRepository();
    interactions = FakeInteractionRepository();
    backed = 0;
    replaced = [];
    container = await testContainer(
      outfits: outfits,
      interactions: interactions,
      adminWearFacts: wearFacts,
      accounts: role == null
          ? null
          : FakeAccountRepository(() async => testAccount(role: role)),
    );
    if (role != null) {
      await tester.runAsync(
        () => container
            .read(sessionControllerProvider.notifier)
            .establish(storedPair),
      );
    }
    await tester.pumpWidget(
      pageHarness(
        container,
        OutfitPage(
          outfitId: 'o1',
          outfit: outfit,
          onBack: () => backed++,
          onReplace: (outfit, {onlyFrom}) => replaced.add(outfit),
        ),
        disableAnimations: disableAnimations,
      ),
    );
    await settleAssets(tester);
  }

  group('page', () {
    testWidgets('shows the header and the current pieces at once', (
      tester,
    ) async {
      final slow = FakeOutfitRepository()
        ..railsHandler = (_) => Completer<OutfitRails>().future;
      await pumpPage(tester, outfit: initial, repository: slow);

      expect(find.text(testL10n.outfitTitle), findsOneWidget);
      expect(find.byType(HorizontalHangTag), findsOneWidget);
      expect(find.byType(RailRow), findsAtLeastNWidgets(2));
      expect(find.text(testL10n.outfitOnLook), findsAtLeastNWidgets(2));
      expect(find.byType(RailBubble), findsAtLeastNWidgets(2));
      expect(find.byType(SewlectSkeleton), findsWidgets);
      expect(outfits.calls, ['getRails:o1']);
    });

    testWidgets('about two and a half rails fit, a piece and a half each', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);

      final rail = tester.getSize(find.byType(RailRow).first);
      final tile = tester.getSize(find.byType(RailTile).first);
      const spec = RailSpec();
      expect(rail.height, greaterThan(220));
      expect(rail.height, lessThan(320));
      expect(tile.width, closeTo(spec.pieceWidthFor(390), 0.5));
      expect(find.byType(RailRow).evaluate().length, lessThan(4));
      expect(find.byType(RailTile).evaluate().length, greaterThan(2));
      final third = tester.getTopLeft(find.byType(RailTile).at(2)).dx;
      expect(third, lessThan(390));
      final fourth = tester.getTopLeft(find.byType(RailTile).at(3)).dx;
      expect(fourth, greaterThan(390 - tile.width));
    });

    testWidgets('the share button shares the outfit link', (tester) async {
      await pumpPage(tester, outfit: initial);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is SewlectIconButton &&
              widget.semanticLabel == testL10n.outfitShare,
        ),
      );
      await tester.pump();

      final sheet = container.read(shareSheetProvider) as FakeShareSheet;
      expect(
        sheet.shared.single.text,
        testL10n.outfitShareText('https://share.test/o/o1'),
      );
    });

    testWidgets('without the outfit it loads it first', (tester) async {
      await pumpPage(tester);

      expect(outfits.calls.first, 'getOutfit:o1');
      expect(find.byType(RailRow), findsAtLeastNWidgets(2));
    });

    testWidgets('a failed first load shows the error state with retry', (
      tester,
    ) async {
      final failing = FakeOutfitRepository();
      var fails = true;
      failing.getOutfitHandler = (id) async {
        if (fails) {
          throw const AppFailure.network();
        }
        return testOutfit(id, roles: fourPieces);
      };
      await pumpPage(tester, repository: failing);

      expect(find.text(testL10n.failureRetry), findsOneWidget);
      expect(find.byType(RailRow), findsNothing);

      fails = false;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(find.byType(RailRow), findsAtLeastNWidgets(2));
    });

    testWidgets('a rails failure keeps the header and retries inline', (
      tester,
    ) async {
      final failing = FakeOutfitRepository();
      var fails = true;
      failing.railsHandler = (id) async {
        if (fails) {
          throw const AppFailure.network();
        }
        return testRails(id, roles: fourPieces);
      };
      await pumpPage(tester, outfit: initial, repository: failing);

      expect(find.byType(HorizontalHangTag), findsOneWidget);
      expect(find.text(testL10n.outfitRailsFailed), findsAtLeastNWidgets(2));
      expect(find.byType(RailTile), findsAtLeastNWidgets(2));

      fails = false;
      await tester.tap(find.text(testL10n.failureRetry).first);
      await settleAssets(tester);

      expect(find.text(testL10n.outfitRailsFailed), findsNothing);
      expect(find.byType(RailTile), findsAtLeastNWidgets(2 * 9));
    });

    testWidgets('the back control goes back', (tester) async {
      await pumpPage(tester, outfit: initial);

      await tester.tap(find.bySemanticsLabel(testL10n.outfitBack));

      expect(backed, 1);
    });

    testWidgets('the AI bubbles are enabled once the rails are loaded', (
      tester,
    ) async {
      final slow = FakeOutfitRepository()
        ..railsHandler = (_) => Completer<OutfitRails>().future;
      await pumpPage(tester, outfit: initial, repository: slow);
      expect(
        tester
            .widgetList<RailBubble>(find.byType(RailBubble))
            .map((bubble) => bubble.onPressed),
        everyElement(isNull),
      );

      await pumpPage(tester, outfit: initial);

      expect(
        tester
            .widgetList<RailBubble>(find.byType(RailBubble))
            .map((bubble) => bubble.onPressed),
        everyElement(isNotNull),
      );
      expect(find.byType(SewlectButton), findsNothing);
    });

    testWidgets('like and save from the header', (tester) async {
      await pumpPage(tester, outfit: initial);

      await tester.tap(find.bySemanticsLabel(RegExp('^${testL10n.feedLike}')));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(testL10n.feedSave));
      await tester.pump();

      expect(interactions.calls, [('o1', 'like', true), ('o1', 'save', true)]);
    });

    testWidgets('see more fills one rail once', (tester) async {
      await pumpPage(tester, outfit: initial);

      expect(find.text(testL10n.outfitSeeMore), findsWidgets);
      await tester.ensureVisible(find.text(testL10n.outfitSeeMore).first);
      await tester.tap(find.text(testL10n.outfitSeeMore).first);
      await settleAssets(tester);

      expect(
        outfits.calls.where((call) => call.startsWith('itemAlternatives')),
        hasLength(1),
      );
    });

    testWidgets('an empty slot rail offers adding', (tester) async {
      final withEmpty = FakeOutfitRepository()
        ..railsHandler = (id) async =>
            testRails(id, emptyRoles: [GarmentRole.outerwear]);
      await pumpPage(tester, outfit: testOutfit('o1'), repository: withEmpty);

      expect(find.text(testL10n.outfitAddOuterwear), findsWidgets);
      expect(find.byType(RailEmptyTile), findsOneWidget);
    });
  });

  group('AI menu', () {
    final railScroll = find.byType(SingleChildScrollView);

    Future<void> openMenuOfFirstClosedRail(WidgetTester tester) async {
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);
    }

    Future<void> tapChip(WidgetTester tester, String label) async {
      final chip = find.text(label);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pump();
    }

    testWidgets('a tap on the bubble opens the panel and renames the rail', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      expect(find.byType(RailAiPanel), findsNothing);

      await openMenuOfFirstClosedRail(tester);

      expect(find.byType(RailAiPanel), findsOneWidget);
      expect(find.text(testL10n.outfitMenuTitle('outerwear')), findsOneWidget);
      expect(find.text(testL10n.outfitRoleOuterwear), findsNothing);
    });

    testWidgets('a pull past the start opens it', (tester) async {
      await pumpPage(tester, outfit: initial);

      await tester.drag(railScroll.first, const Offset(200, 0));
      await settleAssets(tester);

      expect(find.byType(RailAiPanel), findsOneWidget);
    });

    testWidgets('a short pull does not open it', (tester) async {
      await pumpPage(tester, outfit: initial);

      await tester.drag(railScroll.first, const Offset(30, 0));
      await settleAssets(tester);

      expect(find.byType(RailAiPanel), findsNothing);
    });

    testWidgets('the rail keeps its height while the panel is open', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      final before = tester.getSize(find.byType(RailRow).first);

      await openMenuOfFirstClosedRail(tester);

      expect(tester.getSize(find.byType(RailRow).first), before);
    });

    testWidgets('only one panel is open across rails', (tester) async {
      await pumpPage(tester, outfit: initial);

      await openMenuOfFirstClosedRail(tester);
      await openMenuOfFirstClosedRail(tester);

      expect(find.byType(RailAiPanel), findsOneWidget);
      expect(find.text(testL10n.outfitMenuTitle('top')), findsOneWidget);
      expect(find.text(testL10n.outfitRoleOuterwear), findsOneWidget);
    });

    testWidgets(
      'scrolling past the panel closes it without moving the pieces',
      (tester) async {
        await pumpPage(tester, outfit: initial);
        await openMenuOfFirstClosedRail(tester);
        const spec = RailSpec();
        final panelWidth = spec.panelWidthFor(390);

        await tester.drag(
          railScroll.first,
          Offset(-(spec.settledOffsetFor(panelWidth) + 6), 0),
        );
        await settleAssets(tester);

        expect(find.byType(RailAiPanel), findsNothing);
        expect(find.text(testL10n.outfitMenuTitle('outerwear')), findsNothing);
        expect(
          tester.getTopLeft(find.byType(RailTile).first).dx,
          closeTo(spec.listStartPadding, 0.5),
        );
      },
    );

    testWidgets('a chip refines its rail and the header chip clears it', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await openMenuOfFirstClosedRail(tester);

      await tapChip(tester, testL10n.outfitQuickMoreFormal);
      await settleAssets(tester);

      expect(
        outfits.calls.last,
        'refine:o1:o1-outerwear-item:more formal than: Piece outerwear',
      );
      final label = testL10n.outfitRefinementLabel(
        testL10n.outfitQuickMoreFormal,
      );
      expect(find.text(label), findsOneWidget);
      expect(find.text(testL10n.outfitSeeMore), findsWidgets);

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pump();
      await tester.tap(find.text(label));
      await settleAssets(tester);

      expect(find.text(label), findsNothing);
    });

    testWidgets('Cheaper sends no request', (tester) async {
      await pumpPage(tester, outfit: initial);
      await openMenuOfFirstClosedRail(tester);
      final calls = outfits.calls.length;

      await tapChip(tester, testL10n.outfitQuickCheaper);
      await settleAssets(tester);

      expect(outfits.calls, hasLength(calls));
      expect(
        find.text(testL10n.outfitRefinementLabel(testL10n.outfitQuickCheaper)),
        findsOneWidget,
      );
    });

    testWidgets('a refine closes the panel and the rail shows skeletons', (
      tester,
    ) async {
      final slow = FakeOutfitRepository()
        ..refineHandler = (_, _, _) => Completer<List<Alternative>>().future;
      await pumpPage(tester, outfit: initial, repository: slow);
      await openMenuOfFirstClosedRail(tester);

      await tapChip(tester, testL10n.outfitQuickMoreFormal);
      await tester.pump();

      expect(
        find.byType(RailSkeletonTile),
        findsNWidgets(const RailSpec().placeholderCount),
      );
      expect(find.byType(RailAiPanel), findsNothing);
    });

    testWidgets('a refine without results shows the nothing-matched tile', (
      tester,
    ) async {
      final empty = FakeOutfitRepository()
        ..refineHandler = (_, _, _) async => <Alternative>[];
      await pumpPage(tester, outfit: initial, repository: empty);
      await openMenuOfFirstClosedRail(tester);

      await tapChip(tester, testL10n.outfitQuickMoreFormal);
      await settleAssets(tester);

      expect(find.text(testL10n.outfitRefineNothing), findsOneWidget);
      expect(
        find.text(
          testL10n.outfitRefinementLabel(testL10n.outfitQuickMoreFormal),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed refine keeps the rail and shows a toast', (
      tester,
    ) async {
      final failing = FakeOutfitRepository()
        ..refineHandler = (_, _, _) async => throw const AppFailure.network();
      await pumpPage(tester, outfit: initial, repository: failing);
      await openMenuOfFirstClosedRail(tester);

      await tapChip(tester, testL10n.outfitQuickMoreFormal);
      await settleAssets(tester);

      expect(find.byType(RailSkeletonTile), findsNothing);
      expect(container.read(toastControllerProvider), hasLength(1));
    });

    testWidgets('send is disabled while empty, then sends the description', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await openMenuOfFirstClosedRail(tester);
      RailSendButton send() =>
          tester.widget<RailSendButton>(find.byType(RailSendButton));
      expect(send().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(send().onPressed, isNull);

      await tester.enterText(find.byType(TextField), ' something in navy ');
      await tester.pump();
      expect(send().onPressed, isNotNull);

      send().onPressed!();
      await settleAssets(tester);

      expect(
        outfits.calls.last,
        'refine:o1:o1-outerwear-item:something in navy',
      );
      expect(
        find.text(testL10n.outfitRefinementLabel('something in navy')),
        findsOneWidget,
      );
      expect(find.byType(RailAiPanel), findsNothing);
    });

    testWidgets('an empty slot refines through the slot endpoint', (
      tester,
    ) async {
      final withEmpty = FakeOutfitRepository()
        ..railsHandler = (id) async =>
            testRails(id, emptyRoles: [GarmentRole.outerwear]);
      await pumpPage(tester, outfit: testOutfit('o1'), repository: withEmpty);
      await openMenuOfFirstClosedRail(tester);

      await tapChip(tester, testL10n.outfitQuickDarker);
      await settleAssets(tester);

      expect(
        outfits.calls.last,
        'refineEmptySlot:o1:outerwear:a dark outerwear piece',
      );
    });
  });

  group('keyboard', () {
    const keyboard = 320.0;

    Future<void> focusLastDescription(WidgetTester tester) async {
      final bubble = find.byType(RailBubble).last;
      await tester.ensureVisible(bubble);
      await tester.pump();
      await tester.tap(bubble);
      await settleAssets(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(RailAiPanel),
          matching: find.byType(EditableText),
        ),
      );
      await tester.pump();
    }

    Future<void> openKeyboard(WidgetTester tester) async {
      tester.view.viewInsets = const FakeViewPadding(
        bottom: keyboard * goldenPixelRatio,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    testWidgets('the rails keep their height when the keyboard opens', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      final before = tester.getSize(find.byType(RailRow).first);

      await focusLastDescription(tester);
      await openKeyboard(tester);

      expect(tester.getSize(find.byType(RailRow).first), before);
    });

    testWidgets('the last rail panel ends above the keyboard', (tester) async {
      await pumpPage(tester, outfit: initial);

      await focusLastDescription(tester);
      await openKeyboard(tester);

      final panel = tester.getBottomLeft(find.byType(RailAiPanel)).dy;
      expect(panel, lessThanOrEqualTo(phoneSize.height - keyboard + 0.5));
      expect(tester.getTopLeft(find.byType(RailAiPanel)).dy, greaterThan(0));
    });

    testWidgets('the first rail panel is revealed too', (tester) async {
      await pumpPage(tester, outfit: initial);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(RailAiPanel),
          matching: find.byType(EditableText),
        ),
      );
      await tester.pump();

      await openKeyboard(tester);

      final panel = tester.getBottomLeft(find.byType(RailAiPanel)).dy;
      expect(panel, lessThanOrEqualTo(phoneSize.height - keyboard + 0.5));
    });

    testWidgets('the list can scroll past the keyboard only while it is up', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      final list = find.byType(ListView).first;
      final closed = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)).first,
          )
          .position
          .maxScrollExtent;

      await focusLastDescription(tester);
      await openKeyboard(tester);
      final open = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)).first,
          )
          .position
          .maxScrollExtent;

      expect(open, greaterThan(closed));
    });
  });

  group('goldens', () {
    testWidgets('header and rails, one empty', tags: goldenTag, (tester) async {
      final withEmpty = FakeOutfitRepository()
        ..railsHandler = (id) async => testRails(
          id,
          roles: [GarmentRole.top, GarmentRole.bottom, GarmentRole.footwear],
          emptyRoles: [GarmentRole.outerwear],
        );
      await pumpPage(tester, outfit: testOutfit('o1'), repository: withEmpty);

      await expectScreenGolden('outfit_page');
    });

    testWidgets('while the rails load', tags: goldenTag, (tester) async {
      final slow = FakeOutfitRepository()
        ..railsHandler = (_) => Completer<OutfitRails>().future;
      await pumpPage(tester, outfit: initial, repository: slow);

      await expectScreenGolden('outfit_page_loading');
    });

    testWidgets('the AI panel open on a filled slot', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);

      await expectScreenGolden('outfit_menu_open');
    });

    testWidgets('the AI panel open on an empty slot', tags: goldenTag, (
      tester,
    ) async {
      final withEmpty = FakeOutfitRepository()
        ..railsHandler = (id) async => testRails(
          id,
          roles: [GarmentRole.top, GarmentRole.bottom, GarmentRole.footwear],
          emptyRoles: [GarmentRole.outerwear],
        );
      await pumpPage(tester, outfit: testOutfit('o1'), repository: withEmpty);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);

      await expectScreenGolden('outfit_menu_open_empty');
    });

    testWidgets('a rail while it refines', tags: goldenTag, (tester) async {
      final slow = FakeOutfitRepository()
        ..refineHandler = (_, _, _) => Completer<List<Alternative>>().future;
      await pumpPage(tester, outfit: initial, repository: slow);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.outfitQuickMoreFormal));
      await settleAssets(tester, animating: true);

      await expectScreenGolden('outfit_menu_refining');
    });

    testWidgets('a refined rail with its chip', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.outfitQuickMoreFormal));
      await settleAssets(tester);

      await expectScreenGolden('outfit_menu_refined');
    });

    testWidgets('a refine that matched nothing', tags: goldenTag, (
      tester,
    ) async {
      final empty = FakeOutfitRepository()
        ..refineHandler = (_, _, _) async => <Alternative>[];
      await pumpPage(tester, outfit: initial, repository: empty);
      await tester.tap(find.byType(RailBubble).first);
      await settleAssets(tester);
      await tester.tap(find.text(testL10n.outfitQuickMoreFormal));
      await settleAssets(tester);

      await expectScreenGolden('outfit_menu_nothing');
    });

    testWidgets('the piece sheet to swap', tags: goldenTag, (tester) async {
      await pumpPage(tester, outfit: initial);
      final tile = find.byType(RailTile).at(1);
      await tester.tap(tile);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      await expectScreenGolden('piece_sheet_swap');
    });

    testWidgets('the piece sheet to remove', tags: goldenTag, (tester) async {
      await pumpPage(tester, outfit: initial);
      await tester.tap(find.byType(RailTile).first);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      await expectScreenGolden('piece_sheet_remove');
    });

    testWidgets('the piece sheet while loading', tags: goldenTag, (
      tester,
    ) async {
      final slow = FakeOutfitRepository()
        ..productHandler = (_) => Completer<ProductDetail>().future;
      await pumpPage(tester, outfit: initial, repository: slow);
      await tester.tap(find.byType(RailTile).at(1));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      await expectScreenGolden('piece_sheet_loading');
    });
  });

  group('piece sheet', () {
    Future<void> openFirstTile(
      WidgetTester tester, {
      required int index,
    }) async {
      final tile = find.byType(RailTile).at(index);
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);
    }

    testWidgets('an alternative of a filled slot offers Swap in', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);

      await openFirstTile(tester, index: 1);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsOneWidget);
      expect(find.text(testL10n.outfitRemoveFromOutfit), findsNothing);
      expect(find.text('Navy, White'), findsOneWidget);
      expect(find.text('classic'), findsOneWidget);
    });

    testWidgets('the current outerwear offers Remove', (tester) async {
      await pumpPage(tester, outfit: initial);

      await openFirstTile(tester, index: 0);

      expect(find.text(testL10n.outfitRemoveFromOutfit), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsNothing);
    });

    testWidgets('a current top offers no action', (tester) async {
      await pumpPage(tester, outfit: initial);

      final tops = find.byType(RailTile);
      const topIndex = 1 + 8;
      await tester.ensureVisible(tops.at(topIndex));
      await tester.tap(tops.at(topIndex));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsNothing);
      expect(find.text(testL10n.outfitRemoveFromOutfit), findsNothing);
      expect(find.text(testL10n.outfitAddToOutfit), findsNothing);
    });

    testWidgets('an alternative of an empty slot offers Add to outfit', (
      tester,
    ) async {
      final withEmpty = FakeOutfitRepository()
        ..railsHandler = (id) async =>
            testRails(id, emptyRoles: [GarmentRole.outerwear]);
      await pumpPage(tester, outfit: testOutfit('o1'), repository: withEmpty);

      await openFirstTile(tester, index: 0);

      expect(find.text(testL10n.outfitAddToOutfit), findsOneWidget);
    });

    testWidgets('Swap in switches the page and offers undo', (tester) async {
      await pumpPage(tester, outfit: initial);

      await openFirstTile(tester, index: 1);
      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(outfits.calls.last, startsWith('swap:o1:'));
      expect(replaced.single.outfitId, 'o1-swapped');
      expect(find.byType(SewlectSheet), findsNothing);
      expect(find.text(testL10n.outfitUpdated), findsOneWidget);
      expect(find.text(testL10n.outfitUndo), findsOneWidget);
    });

    testWidgets('Swap in gives a medium tap', (tester) async {
      final taps = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            taps.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpPage(tester, outfit: initial);
      await openFirstTile(tester, index: 1);
      taps.clear();

      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(taps, contains('HapticFeedbackType.mediumImpact'));
      expect(taps, isNot(contains('HapticFeedbackType.lightImpact')));
    });

    testWidgets('Undo publishes the reverse replacement and goes back', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await openFirstTile(tester, index: 1);
      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      await tester.tap(find.text(testL10n.outfitUndo));
      await tester.pump();

      final event = container.read(outfitReplacementsProvider);
      expect(event?.previousId, 'o1-swapped');
      expect(event?.next, initial);
      expect(replaced.last, initial);
    });

    testWidgets('Undo still works once the edited page is gone', (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial);
      await openFirstTile(tester, index: 1);
      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);
      final undo = container.read(toastControllerProvider).single.action!;

      await tester.pumpWidget(pageHarness(container, const SizedBox.shrink()));
      undo.onPressed();

      final event = container.read(outfitReplacementsProvider);
      expect(event?.previousId, 'o1-swapped');
      expect(event?.next, initial);
    });

    testWidgets('a failed edit keeps the sheet open and shows a toast', (
      tester,
    ) async {
      final failing = FakeOutfitRepository()
        ..swapHandler = (_, _, _) async => throw const AppFailure.network();
      await pumpPage(tester, outfit: initial, repository: failing);

      await openFirstTile(tester, index: 1);
      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsOneWidget);
      expect(replaced, isEmpty);
      expect(container.read(toastControllerProvider), hasLength(1));
    });

    for (final (role, shown) in [
      (AccountRole.admin, true),
      (AccountRole.premium, false),
      (AccountRole.user, false),
    ]) {
      testWidgets('Fix facts is ${shown ? '' : 'not '}offered to a '
          '${role.name}', (tester) async {
        await pumpPage(tester, outfit: initial, role: role);

        await openFirstTile(tester, index: 1);

        expect(
          find.text(testL10n.wearFactsAction),
          shown ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('Fix facts is not offered while signed out', (tester) async {
      await pumpPage(tester, outfit: initial);

      await openFirstTile(tester, index: 1);

      expect(find.text(testL10n.wearFactsAction), findsNothing);
    });

    testWidgets('Fix facts opens the facts of that piece above the piece '
        'sheet', (tester) async {
      final wear = FakeAdminWearFactsRepository();
      await pumpPage(
        tester,
        outfit: initial,
        role: AccountRole.admin,
        wearFacts: wear,
      );
      await openFirstTile(tester, index: 1);

      await tester.ensureVisible(find.text(testL10n.wearFactsAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.wearFactsAction));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(wear.reads, hasLength(1));
      expect(find.byType(WearFactsSheet), findsOneWidget);
      expect(find.byType(PieceSheet), findsOneWidget);
      expect(find.text('Navy shirt'), findsOneWidget);
    });

    testWidgets('golden: the piece sheet of an admin', tags: goldenTag, (
      tester,
    ) async {
      await pumpPage(tester, outfit: initial, role: AccountRole.admin);
      await openFirstTile(tester, index: 1);
      await tester.ensureVisible(find.text(testL10n.wearFactsAction));
      await tester.pumpAndSettle();

      await expectScreenGolden('piece_sheet_fix_facts');
    });

    testWidgets('a swap that breaks an outfit rule says so, and the sheet '
        'stays open', (tester) async {
      final failing = FakeOutfitRepository()
        ..swapHandler = (_, _, _) async =>
            throw const AppFailure.outfitRuleViolation();
      await pumpPage(tester, outfit: initial, repository: failing);

      await openFirstTile(tester, index: 1);
      await tester.tap(find.text(testL10n.outfitSwapIn));
      await settleAssets(tester, animating: true);
      await tester.pump(sheetMotion);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(replaced, isEmpty);
      final toast = container.read(toastControllerProvider).single;
      expect(toast.tone, ToastTone.error);
      expect(toast.message(testL10n), testL10n.failureOutfitRuleViolation);
      expect(find.text(testL10n.failureOutfitRuleViolation), findsOneWidget);
    });

    testWidgets('a product detail failure shows an error inside the sheet', (
      tester,
    ) async {
      final failing = FakeOutfitRepository()
        ..productHandler = (_) async => throw const AppFailure.network();
      await pumpPage(tester, outfit: initial, repository: failing);

      await openFirstTile(tester, index: 1);

      expect(find.byType(PieceSheet), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsOneWidget);
      expect(find.text(testL10n.outfitSwapIn), findsOneWidget);
    });
  });
}
