import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/turn.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_chat_controller.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_handoff_provider.dart';
import 'package:sewlect/features/stylist/presentation/state/pending_message.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_activity.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_chat_state.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_notice.dart';
import 'package:sewlect/features/stylist/stylist.dart';

import '../../../../helpers/fake_stylist_repository.dart';
import '../../../../helpers/stylist_fixtures.dart';

void main() {
  late FakeStylistRepository repository;
  late ValueNotifier<bool> foreground;

  setUp(() {
    repository = FakeStylistRepository();
    foreground = ValueNotifier(true);
  });

  void withChat(
    String? id,
    void Function(
      FakeAsync async,
      ProviderContainer container,
      StylistChatController controller,
      StylistChatState Function() state,
    )
    body,
  ) {
    fakeAsync((async) {
      final provider = stylistChatControllerProvider(id);
      final container = ProviderContainer(
        overrides: [
          stylistRepositoryProvider.overrideWithValue(repository),
          appForegroundProvider.overrideWithValue(foreground),
        ],
      )..listen(provider, (_, _) {});
      async.flushMicrotasks();
      body(
        async,
        container,
        container.read(provider.notifier),
        () => container.read(provider).requireValue,
      );
      container.dispose();
    });
  }

  void opensAs(ConversationStatus status, {int turnsLeft = 12}) {
    repository.conversationHandler = (id) async => testConversation(
      id: id,
      status: status,
      turnsLeft: turnsLeft,
      messages: planMessages(),
    );
  }

  void searching() =>
      repository.resultsHandler = (_) async =>
          testResults(status: ConversationStatus.executing);

  group('opening', () {
    test('a new chat is empty and calls nothing', () {
      withChat(null, (async, _, _, state) {
        expect(state().untouched, isTrue);
        expect(repository.calls, isEmpty);
      });
    });

    for (final status in [
      ConversationStatus.open,
      ConversationStatus.complete,
      ConversationStatus.failed,
    ]) {
      test('a ${status.name} chat loads without polling', () {
        opensAs(status);

        withChat('c1', (async, _, _, state) {
          async.elapse(const Duration(minutes: 1));

          expect(state().conversation?.status, status);
          expect(repository.calls, ['conversation:c1']);
        });
      });
    }

    test('a searching chat polls', () {
      opensAs(ConversationStatus.executing);
      searching();

      withChat('c1', (async, _, _, state) {
        async.elapse(const Duration(seconds: 4));

        expect(repository.countOf('results:c1'), greaterThanOrEqualTo(2));
        expect(state().conversation?.status, ConversationStatus.executing);
      });
    });
  });

  group('sending', () {
    test('shows the bubble at once, then appends the turn', () {
      withChat('c1', (async, _, controller, state) {
        final reply = Completer<Turn>();
        repository.sendHandler = (_, _) => reply.future;
        unawaited(controller.send('  Outdoors  '));
        async.flushMicrotasks();

        expect(state().pending, const PendingMessage(text: 'Outdoors'));
        expect(state().activity, StylistActivity.sending);
        expect(state().thinking, isTrue);

        reply.complete(testTurn(sent: 'Outdoors', turnsLeft: 11));
        async.flushMicrotasks();

        expect(state().pending, isNull);
        expect(state().activity, StylistActivity.idle);
        expect(state().conversation?.messages, hasLength(4));
        expect(state().conversation?.turnsLeft, 11);
      });
    });

    test('only one message is sent at a time', () {
      repository.sendHandler = (_, _) => Completer<Turn>().future;

      withChat('c1', (async, _, controller, _) {
        unawaited(controller.send('First'));
        var second = true;
        unawaited(controller.send('Second').then((sent) => second = sent));
        async.flushMicrotasks();

        expect(second, isFalse);
        expect(repository.calls, ['conversation:c1', 'send:c1:First']);
      });
    });

    test('blank text is not sent', () {
      withChat(null, (async, _, controller, _) {
        unawaited(controller.send('   '));
        async.flushMicrotasks();

        expect(repository.calls, isEmpty);
      });
    });

    test('the first message creates the chat and hands it on', () {
      withChat(null, (async, container, controller, state) {
        unawaited(controller.send('A wedding'));
        async.flushMicrotasks();

        expect(repository.calls, ['start:A wedding']);
        expect(state().startedId, 'c1');
        expect(
          container.read(stylistHandoffProvider).takeConversation('c1'),
          state().conversation,
        );
      });
    });
  });

  group('send failures', () {
    void failWith(AppFailure failure) =>
        repository.sendHandler = (_, _) async => throw failure;

    void sendAndExpect(void Function(bool sent, StylistChatState state) check) {
      withChat('c1', (async, _, controller, state) {
        bool? sent;
        unawaited(controller.send('Hello').then((value) => sent = value));
        async.flushMicrotasks();

        check(sent!, state());
      });
    }

    test('a blocked message is removed with a gentle line', () {
      failWith(const AppFailure.contentBlocked());

      sendAndExpect((sent, state) {
        expect(sent, isFalse);
        expect(state.pending, isNull);
        expect(state.notice, StylistNotice.blocked);
      });
    });

    test('a rate limit shows the limit line', () {
      failWith(const AppFailure.rateLimited());

      sendAndExpect((sent, state) {
        expect(sent, isFalse);
        expect(state.pending, isNull);
        expect(state.notice, StylistNotice.limit);
      });
    });

    test('a rate limit on a new chat says come back tomorrow', () {
      repository.startHandler = (_) async =>
          throw const AppFailure.rateLimited();

      withChat(null, (async, _, controller, state) {
        unawaited(controller.send('A wedding'));
        async.flushMicrotasks();

        expect(state().notice, StylistNotice.dailyChats);
        expect(state().untouched, isTrue);
      });
    });

    test('a conflict reloads the chat', () {
      failWith(const AppFailure.conflict());

      withChat('c1', (async, _, controller, state) {
        unawaited(controller.send('Hello'));
        async.flushMicrotasks();

        expect(state().pending, isNull);
        expect(repository.countOf('conversation:c1'), 2);
      });
    });

    for (final failure in const [
      AppFailure.upstream(),
      AppFailure.unavailable(),
      AppFailure.network(),
    ]) {
      test('$failure keeps the bubble as failed, and retry resends', () {
        failWith(failure);

        withChat('c1', (async, _, controller, state) {
          unawaited(controller.send('Hello'));
          async.flushMicrotasks();

          expect(
            state().pending,
            const PendingMessage(text: 'Hello', failed: true),
          );

          repository.sendHandler = null;
          unawaited(controller.retry());
          async.flushMicrotasks();

          expect(state().pending, isNull);
          expect(repository.countOf('send:c1:Hello'), 2);
        });
      });
    }
  });

  group('pause', () {
    DateTime tomorrow() => clock.now().add(const Duration(hours: 24));

    test('a paused account is known when a new chat opens', () {
      repository.pausedHandler = () async => tomorrow();

      withChat(null, (async, _, controller, state) {
        expect(state().pausedUntil, isNotNull);

        controller.endPause();

        expect(state().pausedUntil, isNull);
      });
    });

    test('a paused account is known when a chat loads', () {
      repository.pausedHandler = () async => tomorrow();

      withChat('c1', (async, _, _, state) {
        expect(state().pausedUntil, isNotNull);
      });
    });

    for (final failure in const [
      AppFailure.rateLimited(),
      AppFailure.contentBlocked(),
    ]) {
      test('$failure from a paused account shows the pause only', () {
        repository.sendHandler = (_, _) async => throw failure;

        withChat('c1', (async, _, controller, state) {
          repository.pausedHandler = () async => tomorrow();
          unawaited(controller.send('Hello'));
          async.flushMicrotasks();

          expect(state().pausedUntil, isNotNull);
          expect(state().notice, isNull);
          expect(state().pending, isNull);
          expect(state().busy, isFalse);
        });
      });
    }

    test('a reply that was the last strike pauses the chat', () {
      withChat('c1', (async, _, controller, state) {
        repository.pausedHandler = () async => tomorrow();
        unawaited(controller.send('Tell me a joke'));
        async.flushMicrotasks();

        expect(state().pausedUntil, isNotNull);
      });
    });

    test('a pause that has already ended is ignored', () {
      repository
        ..sendHandler = ((_, _) async => throw const AppFailure.rateLimited())
        ..pausedHandler = () async =>
            clock.now().subtract(const Duration(seconds: 1));

      withChat('c1', (async, _, controller, state) {
        unawaited(controller.send('Hello'));
        async.flushMicrotasks();

        expect(state().pausedUntil, isNull);
        expect(state().notice, StylistNotice.limit);
      });
    });

    test('an unreadable status falls back to the limit line', () {
      repository
        ..sendHandler = ((_, _) async => throw const AppFailure.rateLimited())
        ..pausedHandler = () async => throw const AppFailure.unavailable();

      withChat('c1', (async, _, controller, state) {
        unawaited(controller.send('Hello'));
        async.flushMicrotasks();

        expect(state().pausedUntil, isNull);
        expect(state().notice, StylistNotice.limit);
      });
    });
  });

  group('the plan', () {
    test('asking for it appends the reply', () {
      withChat('c1', (async, _, controller, state) {
        unawaited(controller.requestPlan());
        async.flushMicrotasks();

        expect(repository.calls, ['conversation:c1', 'plan:c1']);
        expect(state().conversation?.latestProposal, testProposal);
      });
    });

    test('a rate limit while asking shows the limit line', () {
      repository.planHandler = (_) async =>
          throw const AppFailure.rateLimited();

      withChat('c1', (async, _, controller, state) {
        unawaited(controller.requestPlan());
        async.flushMicrotasks();

        expect(state().notice, StylistNotice.limit);
        expect(state().busy, isFalse);
      });
    });

    test('an unavailable backend while asking shows a toast', () {
      repository.planHandler = (_) async =>
          throw const AppFailure.unavailable();

      withChat('c1', (async, container, controller, _) {
        unawaited(controller.requestPlan());
        async.flushMicrotasks();

        expect(container.read(toastControllerProvider), hasLength(1));
      });
    });

    test('confirming starts the search and polls to completion', () {
      opensAs(ConversationStatus.open);
      var polls = 0;
      repository.resultsHandler = (_) async => testResults(
        status: ++polls < 3
            ? ConversationStatus.executing
            : ConversationStatus.complete,
      );

      withChat('c1', (async, container, controller, state) {
        unawaited(controller.confirm('m3'));
        async.flushMicrotasks();

        expect(state().conversation?.status, ConversationStatus.executing);
        expect(state().conversation?.title, testProposal.title);

        async.elapse(const Duration(seconds: 10));

        expect(state().conversation?.status, ConversationStatus.complete);
        expect(
          container.read(stylistHandoffProvider).takeResults('c1'),
          isNotNull,
        );

        async.elapse(const Duration(minutes: 1));
        expect(polls, 3);
      });
    });

    test('a failed search stops the polling', () {
      opensAs(ConversationStatus.executing);
      repository.resultsHandler = (_) async =>
          testResults(status: ConversationStatus.failed);

      withChat('c1', (async, _, _, state) {
        async.elapse(const Duration(minutes: 1));

        expect(state().conversation?.status, ConversationStatus.failed);
        expect(repository.countOf('results:c1'), 1);
      });
    });

    test('a conflict while confirming reloads the chat', () {
      repository.confirmHandler = (_, _) async =>
          throw const AppFailure.conflict();

      withChat('c1', (async, _, controller, _) {
        unawaited(controller.confirm('m1'));
        async.flushMicrotasks();

        expect(repository.countOf('conversation:c1'), 2);
      });
    });
  });

  group('polling', () {
    setUp(() {
      opensAs(ConversationStatus.executing);
      searching();
    });

    int polls() => repository.countOf('results:c1');

    test('every 2 s for 30 s, then every 5 s', () {
      withChat('c1', (async, _, _, _) {
        async.elapse(const Duration(seconds: 30));
        final early = polls();
        async.elapse(const Duration(seconds: 30));

        expect(early, inInclusiveRange(15, 17));
        expect(polls() - early, inInclusiveRange(5, 7));
      });
    });

    test('pauses while the chat is hidden', () {
      withChat('c1', (async, _, controller, _) {
        async.elapse(const Duration(seconds: 4));
        controller.setVisible(visible: false);
        final before = polls();
        async.elapse(const Duration(seconds: 30));

        expect(polls(), before);

        controller.setVisible(visible: true);
        async.elapse(const Duration(seconds: 6));

        expect(polls(), greaterThan(before));
      });
    });

    test('pauses while the app is backgrounded', () {
      withChat('c1', (async, _, _, _) {
        async.elapse(const Duration(seconds: 4));
        foreground.value = false;
        final before = polls();
        async.elapse(const Duration(seconds: 30));

        expect(polls(), before);
      });
    });

    test('gives up after the cap and can check again', () {
      withChat('c1', (async, _, controller, state) {
        async.elapse(const Duration(minutes: 12));

        expect(state().searchFailure, isNotNull);
        final before = polls();

        controller.checkSearchAgain();
        async.elapse(const Duration(seconds: 4));

        expect(state().searchFailure, isNull);
        expect(polls(), greaterThan(before));
      });
    });
  });
}
