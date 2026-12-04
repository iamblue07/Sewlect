import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/plan_standing.dart';
import 'package:sewlect/features/stylist/domain/models/landing_choice.dart';
import 'package:sewlect/features/stylist/domain/models/message_draft.dart';

import '../../../../helpers/stylist_fixtures.dart';

void main() {
  group('landing choice', () {
    test('no chats shows the start screen', () {
      expect(LandingChoice.resumeId(const []), isNull);
    });

    for (final (status, resumed) in [
      (ConversationStatus.open, 'c1'),
      (ConversationStatus.executing, 'c1'),
      (ConversationStatus.complete, null),
      (ConversationStatus.failed, null),
    ]) {
      test('a latest ${status.name} chat gives $resumed', () {
        expect(
          LandingChoice.resumeId([
            testSummary(status: status),
            testSummary(id: 'older'),
          ]),
          resumed,
        );
      });
    }
  });

  group('message draft', () {
    test('is trimmed', () {
      expect(MessageDraft.sendable('  hello  '), 'hello');
    });

    test('refuses blank and over long text', () {
      expect(MessageDraft.sendable('   '), isNull);
      expect(MessageDraft.sendable('a' * 1001), isNull);
      expect(MessageDraft.sendable('a' * 1000), hasLength(1000));
    });
  });

  group('plans', () {
    test('the last plan of an open chat is current', () {
      final conversation = testConversation(messages: planMessages());

      expect(
        conversation.standingOf(conversation.messages.last),
        PlanStanding.current,
      );
      expect(conversation.canAskForPlan, isFalse);
    });

    test('the plan of a closed chat is confirmed', () {
      final conversation = testConversation(
        status: ConversationStatus.complete,
        messages: planMessages(),
      );

      expect(
        conversation.standingOf(conversation.messages.last),
        PlanStanding.confirmed,
      );
    });

    test('an earlier plan is replaced', () {
      final conversation = testConversation(
        messages: [
          ...planMessages(),
          userMessage('Smarter', sequence: 4),
          stylistReply('', sequence: 5, proposal: testProposal),
        ],
      );

      expect(
        conversation.standingOf(conversation.messages[3]),
        PlanStanding.replaced,
      );
    });

    test('a plan followed by messages is outdated', () {
      final conversation = testConversation(
        messages: [
          ...planMessages(),
          userMessage('One more thing', sequence: 4),
          stylistReply('Of course.', sequence: 5),
        ],
      );

      expect(
        conversation.standingOf(conversation.messages[3]),
        PlanStanding.outdated,
      );
      expect(conversation.canAskForPlan, isTrue);
    });
  });
}
