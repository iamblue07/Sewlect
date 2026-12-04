import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget column(List<Widget> children) => Center(
    child: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  testWidgets('a failed message offers a retry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        column([
          ChatBubble.user(
            text: 'Outdoors',
            failedMessage: 'Not sent.',
            retryLabel: 'Try again',
            onRetry: () => retries++,
          ),
        ]),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('Try again'));

    expect(find.text('Not sent.'), findsOneWidget);
    expect(retries, 1);
  });

  testWidgets('golden: chat bubbles', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([
        const ChatBubble.assistant(
          text: 'Lovely. Is it indoors or outdoors, and how formal?',
        ),
        const SizedBox(height: 12),
        const ChatBubble.user(
          text: 'Outdoors in a garden, nothing too formal please.',
        ),
        const SizedBox(height: 12),
        const ChatBubble.user(text: 'Around €200.', sending: true),
        const SizedBox(height: 12),
        ChatBubble.user(
          text: 'No ties.',
          failedMessage: 'Not sent.',
          retryLabel: 'Try again',
          onRetry: () {},
        ),
      ]),
      size: const Size(360, 340),
      disableAnimations: true,
    );

    await expectGolden('chat_bubble_states');
  });
}
