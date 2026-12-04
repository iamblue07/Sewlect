import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const prompt =
      'Black jeans, white sneakers and a denim jacket for the '
      'weekend';

  TextEditingController textController([String text = '']) {
    final controller = TextEditingController(text: text);
    addTearDown(controller.dispose);
    return controller;
  }

  FocusNode focusNode() {
    final node = FocusNode();
    addTearDown(node.dispose);
    return node;
  }

  Widget bar(
    TextEditingController controller,
    FocusNode node, {
    ValueChanged<String>? onSubmit,
    VoidCallback? onReset,
    bool busy = false,
  }) => Center(
    child: SizedBox(
      width: 358,
      child: SewlectSearchBar(
        controller: controller,
        focusNode: node,
        hint: 'Describe an outfit',
        fieldLabel: 'Search outfits',
        maxLength: 1000,
        onSubmit: onSubmit ?? (_) {},
        resetLabel: 'Back to your feed',
        onReset: onReset,
        busy: busy,
        busyLabel: 'Searching outfits',
      ),
    ),
  );

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
  }

  testWidgets('the search action sends text, never a blank field', (
    tester,
  ) async {
    final sent = <String>[];
    await tester.pumpWidget(
      sewlectTestApp(
        bar(textController(), focusNode(), onSubmit: sent.add),
        disableAnimations: true,
      ),
    );

    await send(tester, '   ');
    expect(sent, isEmpty);

    await send(tester, 'linen shirt');
    expect(sent, ['linen shirt']);
  });

  testWidgets('the field stops at the maximum length', (tester) async {
    final controller = textController();
    await tester.pumpWidget(
      sewlectTestApp(bar(controller, focusNode()), disableAnimations: true),
    );

    await tester.enterText(find.byType(TextField), 'a' * 1200);

    expect(controller.text, hasLength(1000));
  });

  testWidgets('tapping the glyph focuses the field', (tester) async {
    final node = focusNode();
    await tester.pumpWidget(
      sewlectTestApp(bar(textController(), node), disableAnimations: true),
    );

    await tester.tap(find.byType(SewlectIcon));
    await tester.pump();

    expect(node.hasFocus, isTrue);
  });

  testWidgets('the reset button shows only when it can reset', (tester) async {
    var resets = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        bar(textController(prompt), focusNode()),
        disableAnimations: true,
      ),
    );
    expect(find.byType(SewlectIconButton), findsNothing);

    await tester.pumpWidget(
      sewlectTestApp(
        bar(textController(prompt), focusNode(), onReset: () => resets++),
        disableAnimations: true,
      ),
    );
    await tester.tap(find.byType(SewlectIconButton));

    expect(resets, 1);
  });

  testWidgets('an unfocused prompt is shown on one ellipsised line', (
    tester,
  ) async {
    final node = focusNode();
    await tester.pumpWidget(
      sewlectTestApp(
        bar(textController(prompt), node),
        disableAnimations: true,
      ),
    );
    Finder preview() => find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data == prompt &&
          widget.overflow == TextOverflow.ellipsis,
    );
    expect(preview(), findsOneWidget);

    node.requestFocus();
    await tester.pump();

    expect(preview(), findsNothing);
  });

  testWidgets('it is a labelled search field, announced while busy', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        bar(textController(), focusNode(), busy: true),
        disableAnimations: true,
      ),
    );

    expect(find.bySemanticsLabel(RegExp('^Search outfits')), findsWidgets);
    expect(find.bySemanticsLabel('Searching outfits'), findsOneWidget);
    semantics.dispose();
  });

  for (final (name, text, focused, resettable, busy) in [
    ('idle', '', false, false, false),
    ('focused', '', true, false, false),
    ('filled', prompt, false, true, false),
    ('busy', prompt, false, true, true),
  ]) {
    testWidgets('golden: search bar $name', tags: goldenTag, (tester) async {
      final node = focusNode();
      await pumpGolden(
        tester,
        bar(
          textController(text),
          node,
          onReset: resettable ? () {} : null,
          busy: busy,
        ),
        size: const Size(390, 100),
        disableAnimations: true,
        animating: true,
      );
      if (focused) {
        node.requestFocus();
        await settleAssets(tester);
      }

      await expectGolden('search_bar_$name');
    });
  }
}
