import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/state/piece_target.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_sheet.dart';
import 'package:sewlect/features/outfit/presentation/widgets/pinned_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_action_row.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_quota_line.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_sheet.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_account_repository.dart';
import '../../../../helpers/fake_outfit_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/fake_tryon.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeTryonRepository tryon;
  late List<Outfit> adjusted;

  final pieces = testOutfit('o1', roles: fourPieces);
  final outfit = pieces.copyWith(
    totalPrice: pieces.items.fold<double>(
      0,
      (total, item) => total + item.basePrice,
    ),
  );

  late FakeOutfitRepository outfits;

  setUp(() {
    tryon = FakeTryonRepository();
    outfits = FakeOutfitRepository();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    double? budget,
    List<String> styles = const [],
    AccountRole role = AccountRole.premium,
  }) async {
    usePhoneView(tester);
    adjusted = [];
    final container = await testContainer(
      stored: storedPair,
      accounts: FakeAccountRepository(
        () async => testAccount(role: role),
      ),
      outfits: outfits,
      profile: FakeProfileRepository(
        profile: UserProfile(
          averageBudgetPerOutfit: budget,
          styleTags: [
            for (final style in styles) StyleTag(id: style, name: style),
          ],
        ),
      ),
      tryon: tryon,
      photos: FakeBodyPhotoRepository()
        ..stored = [
          BodyPhoto(
            type: PhotoType.front,
            downloadUrl: Uri.parse('https://storage.test/front.jpg'),
          ),
        ],
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        OutfitOverviewPage(
          outfitId: 'o1',
          outfit: outfit,
          onBack: () {},
          onAdjust: adjusted.add,
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var pass = 0; pass < 5; pass++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> openSheet(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settle(tester);
    await settleAssets(tester, animating: true);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  void latest(TryonRequestStatus status) =>
      tryon.latestHandler = (_) async => testTryonStatus(status: status);

  testWidgets('shows the buttons, the summary and the pieces', (tester) async {
    await pumpPage(tester);

    expect(find.text(testL10n.tryonTryItOn), findsOneWidget);
    expect(find.text(testL10n.tryonAdjust), findsOneWidget);
    expect(find.byType(HorizontalHangTag), findsOneWidget);
    expect(find.byType(OutfitGrid), findsOneWidget);
    expect(tryon.calls, ['latest:o1', 'quota']);
    await expectScreenGolden('outfit_overview');
  }, tags: goldenTag);

  testWidgets('adjust hands over the outfit', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text(testL10n.tryonAdjust));
    await tester.pump();

    expect(adjusted, [outfit]);
  });

  testWidgets('a piece opens its sheet', (tester) async {
    await pumpPage(tester);

    await tester.tap(
      find
          .descendant(
            of: find.byType(OutfitGrid),
            matching: find.byType(SewlectPressable),
          )
          .first,
    );
    await settle(tester);

    expect(find.byType(PieceSheet), findsOneWidget);
  });

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  testWidgets('a piece row opens the sheet without actions', (tester) async {
    await pumpPage(tester);
    await reveal(tester, find.byType(PieceRow).first);

    await tester.tap(find.byType(PieceRow).first);
    await settle(tester);

    final sheet = tester.widget<PieceSheet>(find.byType(PieceSheet));
    expect(sheet.target.action, PieceAction.none);
  });

  testWidgets('shows both sections with the budget and matching styles', (
    tester,
  ) async {
    await pumpPage(tester, budget: 200, styles: ['classic']);

    expect(find.text(testL10n.lookPiecesTitle), findsOneWidget);
    expect(find.text(testL10n.lookPiecesCount(4)), findsOneWidget);
    expect(find.byType(PieceRow), findsNWidgets(4));
    expect(find.text('Navy · Cotton · Regular'), findsNWidgets(4));
    expect(find.text(testL10n.lookTitle), findsOneWidget);
    expect(find.byType(FabricSwatch), findsNWidgets(2));
    expect(find.text(testL10n.lookBudgetUnder('€40', '€200')), findsOneWidget);
    expect(tester.widget<PriceTape>(find.byType(PriceTape)).marker, isNotNull);
    final chips = tester.widgetList<SewlectChip>(find.byType(SewlectChip));
    expect(
      {for (final chip in chips) chip.label: chip.selected},
      {'Classic': true, 'Minimalist': false},
    );
    await expectScreenGolden('outfit_overview_budget_under');
  }, tags: goldenTag);

  testWidgets('the look lists every row', (tester) async {
    outfits.productHandler = (id) async => testProductDetail(id).copyWith(
      occasion: id.endsWith('top') ? 'work' : 'weekend',
      season: 'autumn',
      formality: 'smart casual',
    );
    await pumpPage(tester, budget: 200, styles: ['classic']);

    expect(find.byType(SpecRow), findsNWidgets(6));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await settleAssets(tester);
    await expectScreenGolden('outfit_overview_the_look');
  }, tags: goldenTag);

  testWidgets('scrolled, the header stays pinned and floats', (tester) async {
    await pumpPage(tester, budget: 200, styles: ['classic']);
    final before = tester.getTopLeft(find.byType(TryonActionRow));
    final barBefore = tester.getTopLeft(find.byType(OutfitTopBar));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(TryonActionRow)), before);
    expect(tester.getTopLeft(find.byType(OutfitTopBar)), barBefore);
    expect(
      tester.widget<PinnedHeader>(find.byType(PinnedHeader)).floating,
      isTrue,
    );
    await settleAssets(tester);
    await expectScreenGolden('outfit_overview_scrolled');
  }, tags: goldenTag);

  testWidgets('over budget says so', (tester) async {
    await pumpPage(tester, budget: 150);

    expect(find.text(testL10n.lookBudgetOver('€10', '€150')), findsOneWidget);
    await reveal(tester, find.byType(PriceTape));
    await expectScreenGolden('outfit_overview_budget_over');
  }, tags: goldenTag);

  testWidgets('without a budget there is no line and no pin', (tester) async {
    await pumpPage(tester);

    expect(tester.widget<PriceTape>(find.byType(PriceTape)).marker, isNull);
    expect(find.textContaining('budget'), findsNothing);
    await reveal(tester, find.byType(PriceTape));
    await expectScreenGolden('outfit_overview_no_budget');
  }, tags: goldenTag);

  testWidgets('loading details show skeletons', (tester) async {
    outfits.productHandler = (_) => Completer<ProductDetail>().future;
    await pumpPage(tester);

    expect(find.byType(SpecRow), findsNothing);
    expect(
      tester.widgetList<PieceRow>(find.byType(PieceRow)),
      everyElement(
        isA<PieceRow>().having((row) => row.detailLoading, 'loading', isTrue),
      ),
    );
    await reveal(tester, find.text(testL10n.lookTitle));
    await expectScreenGolden('outfit_overview_loading_details');
  }, tags: goldenTag);

  testWidgets('a failed detail drops only that detail line', (tester) async {
    outfits.productHandler = (id) async => id == outfit.items.first.productId
        ? throw const AppFailure.network()
        : testProductDetail(id);
    await pumpPage(tester);

    expect(find.text('Navy · Cotton · Regular'), findsNWidgets(3));
    expect(find.text(testL10n.lookTitle), findsOneWidget);
  });

  testWidgets('when every detail fails the look is hidden', (tester) async {
    outfits.productHandler = (_) async => throw const AppFailure.network();
    await pumpPage(tester);

    expect(find.text(testL10n.lookPiecesTitle), findsOneWidget);
    expect(find.text(testL10n.lookTitle), findsNothing);
  });

  testWidgets('without a render there is no hero switch', (tester) async {
    await pumpPage(tester);

    expect(find.byType(SewlectSegmentedControl), findsNothing);
  });

  testWidgets('the hero shows the render and resets after a redo', (
    tester,
  ) async {
    latest(TryonRequestStatus.complete);
    await pumpPage(tester);

    await tester.tap(find.text(testL10n.lookHeroOnYou));
    await settle(tester);
    await settleAssets(tester, animating: true);
    expect(find.byType(TryonFrame), findsOneWidget);
    expect(find.byType(OutfitGrid), findsNothing);
    await expectScreenGolden('outfit_overview_on_you');

    await openSheet(tester, testL10n.tryonViewResults);
    await tester.tap(find.text(testL10n.tryonRedo));
    await settle(tester);
    await tester.tap(find.text(testL10n.tryonRedo));
    await settle(tester);

    expect(find.byType(SewlectSegmentedControl), findsNothing);
    expect(find.byType(OutfitGrid), findsOneWidget);
    await close(tester);
  }, tags: goldenTag);

  testWidgets('the intro shows the quota and starts a render', (tester) async {
    await pumpPage(tester);
    await openSheet(tester, testL10n.tryonTryItOn);

    expect(find.text(testL10n.tryonIntro), findsOneWidget);
    expect(find.text(testL10n.tryonQuotaLeft(3, 5)), findsOneWidget);
    expect(tryon.calls, ['latest:o1', 'quota', 'quota']);
    expect(find.text(testL10n.tryonFreeNote), findsNothing);
    await expectScreenGolden('tryon_intro');

    await tester.tap(find.text(testL10n.tryonStart));
    await settle(tester);

    expect(tryon.countOf('submit:o1:false'), 1);
    expect(find.text(testL10n.tryonRenderingHint), findsOneWidget);
    await close(tester);
  }, tags: goldenTag);

  testWidgets('an unknown quota hides the count and allows a start', (
    tester,
  ) async {
    tryon.quotaHandler = () async => throw const AppFailure.unavailable();
    await pumpPage(tester);
    await openSheet(tester, testL10n.tryonTryItOn);

    expect(find.byType(TryonQuotaLine), findsNothing);
    await tester.tap(find.text(testL10n.tryonStart));
    await settle(tester);

    expect(tryon.countOf('submit:o1:false'), 1);
    await close(tester);
  });

  testWidgets('repeated poll failures offer a retry', (tester) async {
    latest(TryonRequestStatus.processing);
    tryon.statusHandler = (_) async => throw const AppFailure.upstream();
    await pumpPage(tester);
    await openSheet(tester, testL10n.tryonRenderingPercent(25));
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);

    expect(find.text(testL10n.tryonPollFailed), findsOneWidget);
    final count = tryon.countOf('status:r1');
    await tester.tap(find.text(testL10n.failureRetry));
    await settle(tester);

    expect(tryon.countOf('status:r1'), greaterThan(count));
    expect(find.text(testL10n.tryonPollFailed), findsNothing);
    await close(tester);
  });

  testWidgets('without renders left, start is disabled', (tester) async {
    tryon.quotaHandler = () async => const TryonQuota(limit: 5, remaining: 0);
    await pumpPage(tester);
    await openSheet(tester, testL10n.tryonTryItOn);

    expect(find.text(testL10n.tryonQuotaUsedUp), findsOneWidget);
    await tester.tap(find.text(testL10n.tryonStart));
    await settle(tester);

    expect(tryon.countOf('submit:o1:false'), 0);
  });

  testWidgets('a render shows progress, then offers the result', (
    tester,
  ) async {
    latest(TryonRequestStatus.processing);
    var done = false;
    tryon.statusHandler = (_) async => testTryonStatus(
      status: done
          ? TryonRequestStatus.complete
          : TryonRequestStatus.processing,
    );
    await pumpPage(tester);

    expect(find.text(testL10n.tryonRenderingPercent(25)), findsOneWidget);
    await expectScreenGolden('outfit_overview_rendering');

    await openSheet(tester, testL10n.tryonRenderingPercent(25));
    await expectScreenGolden('tryon_rendering');

    done = true;
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(find.text(testL10n.tryonDone), findsOneWidget);
    await expectScreenGolden('tryon_done');

    await tester.tap(find.text(testL10n.tryonViewResults).last);
    await settle(tester);
    expect(find.byType(TryonFrame), findsOneWidget);
    await close(tester);
  }, tags: goldenTag);

  testWidgets('the result compares, saves, shares and confirms a redo', (
    tester,
  ) async {
    latest(TryonRequestStatus.complete);
    await pumpPage(tester);
    await expectScreenGolden('outfit_overview_complete');

    await openSheet(tester, testL10n.tryonViewResults);
    expect(find.byType(TryonSheet), findsOneWidget);
    expect(find.text(testL10n.tryonSave), findsOneWidget);
    expect(find.text(testL10n.tryonShare), findsOneWidget);
    expect(find.text(testL10n.tryonHoldToCompare), findsOneWidget);
    await expectScreenGolden('tryon_result');

    final press = await tester.startGesture(
      tester.getCenter(find.byType(TryonFrame)),
    );
    await settle(tester);
    await settleAssets(tester, animating: true);
    expect(find.bySemanticsLabel(testL10n.tryonPhotoLabel), findsOneWidget);
    await expectScreenGolden('tryon_compare');
    await press.up();
    await settle(tester);

    await tester.tap(find.text(testL10n.tryonRedo));
    await settle(tester);
    expect(find.text(testL10n.tryonRedoConfirmCount(3)), findsOneWidget);
    expect(tryon.countOf('submit:o1:true'), 0);
    await expectScreenGolden('tryon_redo_confirm');

    await tester.tap(find.text(testL10n.tryonRedo));
    await settle(tester);
    expect(tryon.countOf('submit:o1:true'), 1);
    await close(tester);
  }, tags: goldenTag);

  testWidgets('a failed render offers a free retry', (tester) async {
    latest(TryonRequestStatus.failed);
    await pumpPage(tester);
    await openSheet(tester, testL10n.tryonTryItOn);

    expect(find.text(testL10n.tryonFailed), findsOneWidget);
    await expectScreenGolden('tryon_failed');

    await tester.tap(find.text(testL10n.tryonTryAgain));
    await settle(tester);

    expect(tryon.countOf('submit:o1:false'), 1);
    await close(tester);
  }, tags: goldenTag);

  testWidgets('polling stops while another page covers the overview', (
    tester,
  ) async {
    latest(TryonRequestStatus.processing);
    final visible = ValueNotifier(true);
    addTearDown(visible.dispose);
    usePhoneView(tester);
    final container = await testContainer(tryon: tryon);
    await tester.pumpWidget(
      pageHarness(
        container,
        ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (context, enabled, child) =>
              TickerMode(enabled: enabled, child: child!),
          child: OutfitOverviewPage(
            outfitId: 'o1',
            outfit: outfit,
            onBack: () {},
            onAdjust: (_) {},
          ),
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump(const Duration(seconds: 4));

    visible.value = false;
    await tester.pump();
    await tester.pump();
    final count = tryon.countOf('status:r1');
    await tester.pump(const Duration(seconds: 30));

    expect(tryon.countOf('status:r1'), count);
    await close(tester);
  });

  group('access', () {
    const free = TryonQuota(
      limit: 5,
      remaining: 5,
      freeTryonAvailable: true,
    );
    final locked = find.byKey(const ValueKey('tryon-locked'));

    testWidgets('a free render is offered in the bar and the intro', (
      tester,
    ) async {
      tryon.quotaHandler = () async => free;
      await pumpPage(tester, role: AccountRole.user);

      expect(find.text(testL10n.tryonTryItOnFree), findsOneWidget);
      expect(find.text(testL10n.tryonTryItOn), findsNothing);
      await expectScreenGolden('outfit_overview_free_tryon');

      await openSheet(tester, testL10n.tryonTryItOnFree);

      expect(find.text(testL10n.tryonFreeNote), findsOneWidget);
      expect(find.byType(TryonQuotaLine), findsNothing);
      expect(locked, findsNothing);
      await expectScreenGolden('tryon_intro_free');
      await close(tester);
    }, tags: goldenTag);

    testWidgets('a locked account sees the lock and the explanation', (
      tester,
    ) async {
      await pumpPage(tester, role: AccountRole.user);

      expect(find.text(testL10n.tryonTryItOn), findsOneWidget);
      expect(find.text(testL10n.tryonTryItOnFree), findsNothing);
      await expectScreenGolden('outfit_overview_locked_tryon');

      await openSheet(tester, testL10n.tryonTryItOn);

      expect(locked, findsOneWidget);
      expect(find.text(testL10n.tryonLockedTitle), findsOneWidget);
      expect(find.text(testL10n.tryonLockedAsk), findsOneWidget);
      expect(find.text(testL10n.tryonStart), findsNothing);
      expect(find.text(testL10n.tryonClose), findsOneWidget);
      expect(tryon.countOf('submit:o1:false'), 0);
      await expectScreenGolden('tryon_locked');

      await tester.tap(find.text(testL10n.tryonClose));
      await settle(tester);

      expect(find.byType(TryonSheet), findsNothing);
      await close(tester);
    }, tags: goldenTag);

    testWidgets('a premium account never sees the free offer', (tester) async {
      tryon.quotaHandler = () async => free;
      await pumpPage(tester);

      expect(find.text(testL10n.tryonTryItOn), findsOneWidget);
      expect(find.text(testL10n.tryonTryItOnFree), findsNothing);
      await openSheet(tester, testL10n.tryonTryItOn);

      expect(find.text(testL10n.tryonFreeNote), findsNothing);
      expect(locked, findsNothing);
      await close(tester);
    });

    testWidgets('a locked account keeps its result, redo becomes Premium', (
      tester,
    ) async {
      latest(TryonRequestStatus.complete);
      await pumpPage(tester, role: AccountRole.user);
      await openSheet(tester, testL10n.tryonViewResults);

      expect(find.text(testL10n.tryonSave), findsOneWidget);
      expect(find.text(testL10n.tryonShare), findsOneWidget);
      expect(find.text(testL10n.tryonRedo), findsNothing);
      final redo = tester.widget<SewlectButton>(
        find.byKey(const ValueKey('tryon-redo-locked')),
      );
      expect(redo.onPressed, isNull);
      expect(find.text(testL10n.tryonRedoLocked), findsOneWidget);
      await expectScreenGolden('tryon_result_locked');
      await close(tester);
    }, tags: goldenTag);

    testWidgets('a refused start switches to the lock without a toast', (
      tester,
    ) async {
      var granted = true;
      tryon
        ..submitHandler = (_, {required fresh}) async {
          granted = false;
          throw const AppFailure.forbidden();
        }
        ..quotaHandler = () async =>
            granted ? free : const TryonQuota(limit: 5, remaining: 5);
      await pumpPage(tester, role: AccountRole.user);
      await openSheet(tester, testL10n.tryonTryItOnFree);

      await tester.tap(find.text(testL10n.tryonStart));
      await settle(tester);

      expect(locked, findsOneWidget);
      expect(find.byType(SewlectToast), findsNothing);
      expect(find.text(testL10n.tryonStart), findsNothing);
      await close(tester);
    });

    testWidgets('redoing a free render says it uses the free try-on', (
      tester,
    ) async {
      latest(TryonRequestStatus.complete);
      tryon.quotaHandler = () async => free;
      await pumpPage(tester, role: AccountRole.user);
      await openSheet(tester, testL10n.tryonViewResults);

      await tester.tap(find.text(testL10n.tryonRedo));
      await settle(tester);

      expect(find.text(testL10n.tryonRedoConfirmFree), findsOneWidget);
      expect(tryon.countOf('submit:o1:true'), 0);
      await close(tester);
    });
  });
}
