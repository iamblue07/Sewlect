import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';
import 'package:sewlect/features/stylist/stylist.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_stylist_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/stylist_fixtures.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeStylistRepository repository;
  late List<String?> newChats;
  late List<String> openedResults;

  setUp(() {
    repository = FakeStylistRepository();
    newChats = [];
    openedResults = [];
  });

  void chatIs({
    ConversationStatus status = ConversationStatus.open,
    int turnsLeft = 12,
    bool planned = true,
  }) {
    repository.conversationHandler = (id) async => testConversation(
      id: id,
      status: status,
      turnsLeft: turnsLeft,
      messages: planned ? planMessages() : questionMessages(),
      title: planned ? testProposal.title : null,
    );
  }

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    bool animating = false,
  }) async {
    usePhoneView(tester);
    final container = await testContainer(stylist: repository);
    await tester.pumpWidget(
      pageHarness(
        container,
        Material(type: MaterialType.transparency, child: page),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester, animating: animating);
  }

  Future<void> pumpStart(WidgetTester tester) => pump(
    tester,
    StylistPage(
      onOpenChat: (_) {},
      onOpenHistory: () {},
      onNewChat: ({draft}) => newChats.add(draft),
      onOpenResults: openedResults.add,
    ),
  );

  Future<void> pumpChat(WidgetTester tester, {bool animating = false}) => pump(
    tester,
    StylistChatPage(
      conversationId: 'c1',
      onOpenChat: (_) {},
      onOpenHistory: () {},
      onNewChat: ({draft}) => newChats.add(draft),
      onOpenResults: openedResults.add,
    ),
    animating: animating,
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byType(SewlectOrbButton));
    await tester.pump();
    await tester.pump();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  group('start screen', () {
    testWidgets('greets, and a starter fills the field without sending', (
      tester,
    ) async {
      await pumpStart(tester);

      expect(find.text(testL10n.stylistGreeting), findsOneWidget);
      expect(find.byType(SewlectChip), findsNWidgets(4));

      await tester.tap(find.text(testL10n.stylistStarterWedding));
      await tester.pump();

      expect(fieldText(tester), testL10n.stylistStarterWedding);
      expect(repository.calls, ['history:0:20']);
    });

    testWidgets('golden: start screen', tags: goldenTag, (tester) async {
      await pumpStart(tester);

      await expectScreenGolden('stylist_start');
    });
  });

  group('thread', () {
    testWidgets('shows the messages oldest first with the plan', (
      tester,
    ) async {
      chatIs();
      await pumpChat(tester);
      final messages = planMessages();

      expect(
        [for (final message in messages) top(tester, message.content)],
        orderedEquals(
          [for (final message in messages) top(tester, message.content)]
            ..sort(),
        ),
      );
      expect(find.byType(PlanCard), findsOneWidget);
      expect(find.text(testL10n.stylistFindOutfits), findsOneWidget);
      expect(find.text(testL10n.stylistKeepTalking), findsOneWidget);
      expect(find.text(testL10n.stylistMakePlan), findsNothing);
    });

    testWidgets('keep talking focuses the field', (tester) async {
      chatIs();
      await pumpChat(tester);

      await tester.tap(find.text(testL10n.stylistKeepTalking));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
    });

    testWidgets('find outfits confirms and shows the search', (tester) async {
      chatIs();
      repository.resultsHandler = (_) async =>
          testResults(status: ConversationStatus.executing);
      await pumpChat(tester);

      await tester.tap(find.text(testL10n.stylistFindOutfits));
      await settleAssets(tester, animating: true);

      expect(repository.countOf('confirm:c1:m3'), 1);
      expect(find.text(testL10n.stylistSearching), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ResultsCard),
          matching: find.byType(ShimmeringOrb),
        ),
        findsNothing,
      );
      expect(find.text(testL10n.stylistPlanConfirmed), findsOneWidget);
      expect(find.byType(SewlectComposer), findsNothing);
      await close(tester);
    });

    testWidgets('a newer plan replaces the older one', (tester) async {
      repository.conversationHandler = (id) async => testConversation(
        id: id,
        messages: [
          ...planMessages(),
          userMessage('A bit smarter', sequence: 4),
          stylistReply('', sequence: 5, proposal: testProposal),
        ],
      );
      await pumpChat(tester);

      expect(find.text(testL10n.stylistPlanReplaced), findsOneWidget);
      expect(find.text(testL10n.stylistFindOutfits), findsOneWidget);
    });

    testWidgets('golden: question, plan and typing', tags: goldenTag, (
      tester,
    ) async {
      chatIs();
      repository.sendHandler = (_, _) => Completer<Turn>().future;
      await pumpChat(tester);
      await send(tester, 'Could it be a bit smarter?');
      await settleAssets(tester, animating: true);

      await expectScreenGolden('stylist_thread_typing');
    });

    testWidgets('golden: replaced and newer plan', tags: goldenTag, (
      tester,
    ) async {
      repository.conversationHandler = (id) async => testConversation(
        id: id,
        messages: [
          ...planMessages(),
          userMessage('A bit smarter', sequence: 4),
          stylistReply('', sequence: 5, proposal: testProposal),
        ],
      );
      await pumpChat(tester);

      await expectScreenGolden('stylist_thread_replaced');
    });
  });

  group('search results', () {
    testWidgets('golden: searching', tags: goldenTag, (tester) async {
      chatIs(status: ConversationStatus.executing);
      repository.resultsHandler = (_) async =>
          testResults(status: ConversationStatus.executing);
      await pumpChat(tester, animating: true);

      await expectScreenGolden('stylist_searching');
      await close(tester);
    });

    testWidgets('a finished chat offers the outfits and is closed', (
      tester,
    ) async {
      chatIs(status: ConversationStatus.complete);
      repository.resultsHandler = (_) async => testResults(
        outfits: [testOutfit('a'), testOutfit('b'), testOutfit('c')],
      );
      await pumpChat(tester);

      expect(find.text(testL10n.stylistResultsReady), findsOneWidget);
      expect(find.text(testL10n.stylistClosed), findsOneWidget);
      expect(find.byType(SewlectComposer), findsNothing);

      await tester.tap(find.text(testL10n.stylistViewOutfits(3)));

      expect(openedResults, ['c1']);
    });

    testWidgets('golden: done', tags: goldenTag, (tester) async {
      chatIs(status: ConversationStatus.complete);
      repository.resultsHandler = (_) async => testResults(
        outfits: [testOutfit('a'), testOutfit('b'), testOutfit('c')],
      );
      await pumpChat(tester);

      await expectScreenGolden('stylist_done');
    });

    testWidgets('a failed search starts a new chat with the title', (
      tester,
    ) async {
      chatIs(status: ConversationStatus.failed);
      await pumpChat(tester);

      expect(find.text(testL10n.stylistSearchFailed), findsOneWidget);
      expect(find.text(testL10n.stylistClosed), findsNothing);

      await tester.tap(find.text(testL10n.stylistStartNewChat));

      expect(newChats, [testProposal.title]);
    });

    testWidgets('a search with no matches says it once', (tester) async {
      chatIs(status: ConversationStatus.complete);
      await pumpChat(tester);

      expect(find.text(testL10n.stylistNoMatches), findsOneWidget);
      expect(find.text(testL10n.stylistStartNewChat), findsOneWidget);
      expect(find.text(testL10n.stylistClosed), findsNothing);
    });

    testWidgets('golden: failed search', tags: goldenTag, (tester) async {
      chatIs(status: ConversationStatus.failed);
      await pumpChat(tester);

      await expectScreenGolden('stylist_failed');
    });
  });

  group('footer', () {
    testWidgets('no counter above five messages left', (tester) async {
      chatIs(turnsLeft: 6, planned: false);
      await pumpChat(tester);

      expect(find.text(testL10n.stylistTurnsLeft(6)), findsNothing);
      expect(find.text(testL10n.stylistMakePlan), findsOneWidget);
    });

    testWidgets('a counter from five messages left', (tester) async {
      chatIs(turnsLeft: 5, planned: false);
      await pumpChat(tester);

      expect(find.text(testL10n.stylistTurnsLeft(5)), findsOneWidget);
    });

    testWidgets('make the plan asks for it', (tester) async {
      chatIs(planned: false);
      await pumpChat(tester);

      await tester.tap(find.text(testL10n.stylistMakePlan));
      await settleAssets(tester);

      expect(repository.countOf('plan:c1'), 1);
      expect(find.byType(PlanCard), findsOneWidget);
    });

    testWidgets('no messages left offers only the plan', (tester) async {
      chatIs(turnsLeft: 0, planned: false);
      await pumpChat(tester);

      expect(find.byType(SewlectComposer), findsNothing);
      expect(find.text(testL10n.stylistMakePlan), findsOneWidget);
    });

    testWidgets('no messages left with a plan points to it', (tester) async {
      chatIs(turnsLeft: 0);
      await pumpChat(tester);

      expect(find.text(testL10n.stylistNoTurnsLeft), findsOneWidget);
      expect(find.byType(SewlectComposer), findsNothing);
    });

    testWidgets('golden: near the limit', tags: goldenTag, (tester) async {
      chatIs(turnsLeft: 2, planned: false);
      await pumpChat(tester);

      await expectScreenGolden('stylist_near_limit');
    });

    testWidgets('a failed send keeps the text and offers a retry', (
      tester,
    ) async {
      chatIs(planned: false);
      repository.sendHandler = (_, _) async => throw const AppFailure.network();
      await pumpChat(tester);

      await send(tester, 'Outdoors');
      await settleAssets(tester);

      expect(find.text(testL10n.stylistNotSent), findsOneWidget);
      expect(find.text(testL10n.failureRetry), findsOneWidget);
      expect(fieldText(tester), 'Outdoors');

      repository.sendHandler = null;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(find.text(testL10n.stylistNotSent), findsNothing);
      expect(fieldText(tester), isEmpty);
    });

    void pausedFor(Duration left) {
      DateTime? until;
      repository.pausedHandler = () async => until ??= clock.now().add(left);
    }

    testWidgets('a paused chat counts down instead of offering the field', (
      tester,
    ) async {
      chatIs(planned: false);
      pausedFor(const Duration(seconds: 90));
      await pumpChat(tester);

      expect(find.text(testL10n.stylistPaused), findsOneWidget);
      expect(find.byType(SewlectComposer), findsNothing);
      expect(find.text(testL10n.stylistMakePlan), findsNothing);

      await tester.pump(const Duration(seconds: 91));
      await tester.pump();

      expect(find.text(testL10n.stylistPaused), findsNothing);
      expect(find.byType(SewlectComposer), findsOneWidget);
    });

    testWidgets('a paused new chat offers no starters', (tester) async {
      pausedFor(const Duration(hours: 1));
      await pumpStart(tester);

      expect(find.text(testL10n.stylistPaused), findsOneWidget);
      expect(find.byType(SewlectChip), findsNothing);
      await close(tester);
    });

    testWidgets('golden: paused', tags: goldenTag, (tester) async {
      chatIs(planned: false);
      pausedFor(const Duration(hours: 23, minutes: 59));
      await pumpChat(tester);

      await expectScreenGolden('stylist_paused');
      await close(tester);
    });

    testWidgets('a blocked message shows the line and keeps the text', (
      tester,
    ) async {
      chatIs(planned: false);
      repository.sendHandler = (_, _) async =>
          throw const AppFailure.contentBlocked();
      await pumpChat(tester);

      await send(tester, 'Tell me a joke');
      await settleAssets(tester);

      expect(find.text(testL10n.stylistBlocked), findsOneWidget);
      expect(fieldText(tester), 'Tell me a joke');
    });
  });
}
