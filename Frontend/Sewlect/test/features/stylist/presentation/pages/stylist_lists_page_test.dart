import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_stylist_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/stylist_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeStylistRepository repository;
  late List<String> openedChats;
  late List<Outfit> openedOutfits;
  late List<String?> newChats;
  late int started;

  setUp(() {
    repository = FakeStylistRepository();
    openedChats = [];
    openedOutfits = [];
    newChats = [];
    started = 0;
  });

  Future<void> pump(WidgetTester tester, Widget page) async {
    usePhoneView(tester);
    final container = await testContainer(stylist: repository);
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(type: MaterialType.transparency, child: page),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Future<void> pumpResults(WidgetTester tester, List<Outfit> outfits) {
    repository
      ..resultsHandler = ((_) async => testResults(outfits: outfits))
      ..conversationHandler = (id) async => testConversation(
        id: id,
        status: ConversationStatus.complete,
        messages: planMessages(),
        title: testProposal.title,
      );
    return pump(
      tester,
      StylistResultsPage(
        conversationId: 'c1',
        onBack: () {},
        onOpenOutfit: openedOutfits.add,
        onStartNew: ({draft}) => newChats.add(draft),
      ),
    );
  }

  Future<void> pumpHistory(WidgetTester tester) => pump(
    tester,
    StylistHistoryPage(
      onBack: () {},
      onOpenChat: openedChats.add,
      onStartChat: () => started++,
    ),
  );

  void withChats() {
    final today = clock.now();
    repository.summaries = [
      testSummary(title: testProposal.title, updatedAt: today),
      testSummary(
        id: 'c2',
        status: ConversationStatus.complete,
        title: 'Smart casual for the office',
        updatedAt: DateTime(today.year, today.month, today.day - 1, 12),
      ),
      testSummary(
        id: 'c3',
        status: ConversationStatus.failed,
        updatedAt: DateTime(2020, 11, 20, 12),
      ),
    ];
  }

  group('results page', () {
    testWidgets('heads the feed with the search', (tester) async {
      await pumpResults(tester, [testOutfit('a'), testOutfit('b')]);

      expect(find.text(testProposal.title), findsOneWidget);
      expect(find.text(testL10n.stylistForYou), findsOneWidget);
      expect(find.text(testL10n.stylistOutfitCount(2)), findsOneWidget);
      expect(find.text(testProposal.summary), findsOneWidget);
      expect(find.byType(FeedList), findsOneWidget);

      await tester.tap(find.text(testL10n.stylistMore));
      await tester.pump();

      expect(find.text(testL10n.stylistLess), findsOneWidget);
    });

    testWidgets('an empty result offers a new chat', (tester) async {
      await pumpResults(tester, const []);

      expect(find.text(testL10n.stylistNoMatches), findsOneWidget);

      await tester.tap(find.text(testL10n.stylistStartNewChat));

      expect(newChats, [testProposal.title]);
    });

    testWidgets('golden: results', tags: goldenTag, (tester) async {
      await pumpResults(tester, [testOutfit('a'), testOutfit('b')]);

      await expectScreenGolden('stylist_results');
    });
  });

  group('history', () {
    testWidgets('lists chats with status and date, and opens one', (
      tester,
    ) async {
      withChats();
      await pumpHistory(tester);

      expect(find.byType(HistoryRow), findsNWidgets(3));
      expect(find.text(testL10n.stylistStatusOpen), findsOneWidget);
      expect(find.text(testL10n.stylistStatusDone), findsOneWidget);
      expect(find.text(testL10n.stylistStatusFailed), findsOneWidget);
      expect(find.text(testL10n.stylistToday), findsOneWidget);
      expect(find.text(testL10n.stylistYesterday), findsOneWidget);
      expect(find.text(testL10n.stylistUntitled), findsOneWidget);

      await tester.tap(find.text('Smart casual for the office'));
      await tester.pumpAndSettle();

      expect(openedChats, ['c2']);
    });

    testWidgets('delete asks first', (tester) async {
      withChats();
      await pumpHistory(tester);
      final delete = find.byWidgetPredicate(
        (widget) =>
            widget is SewlectIconButton &&
            widget.semanticLabel == testL10n.stylistDelete(testProposal.title),
      );

      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.text(testL10n.stylistDeleteConfirm), findsOneWidget);

      await tester.tap(find.text(testL10n.stylistDeleteKeep));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryRow), findsNWidgets(3));

      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.stylistDeleteAction));
      await tester.pumpAndSettle();

      expect(find.byType(HistoryRow), findsNWidgets(2));
      expect(repository.countOf('delete:c1'), 1);
    });

    testWidgets('an empty history offers a chat', (tester) async {
      await pumpHistory(tester);

      expect(find.text(testL10n.stylistHistoryEmptyTitle), findsOneWidget);

      await tester.tap(find.text(testL10n.stylistStartChat));

      expect(started, 1);
    });

    testWidgets('golden: history', tags: goldenTag, (tester) async {
      withChats();
      await pumpHistory(tester);

      await expectScreenGolden('stylist_history');
    });

    testWidgets('golden: empty history', tags: goldenTag, (tester) async {
      await pumpHistory(tester);

      await expectScreenGolden('stylist_history_empty');
    });
  });
}
