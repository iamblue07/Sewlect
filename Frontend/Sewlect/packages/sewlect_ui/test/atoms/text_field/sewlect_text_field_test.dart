import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget column(List<Widget> children) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        for (final child in children) ...[child, const SizedBox(height: 10)],
      ],
    ),
  );

  testWidgets('hint, value, error, disabled and password', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        const SewlectTextField(label: 'Email', hint: 'you@example.com'),
        SewlectTextField(
          label: 'Email',
          controller: TextEditingController(text: 'daniel@sewlect.app'),
        ),
        SewlectTextField(
          label: 'Email',
          controller: TextEditingController(text: 'daniel@sewlect'),
          error: 'Enter a full email address.',
        ),
        const SewlectTextField(label: 'Name', hint: 'Daniel', enabled: false),
        SewlectTextField.password(
          label: 'Password',
          showPasswordLabel: 'Show password',
          hidePasswordLabel: 'Hide password',
          controller: TextEditingController(text: 'secret-pass'),
        ),
      ]),
      size: const Size(360, 420),
    );
    await expectGolden('text_field_states');
  });

  testWidgets('focused shows the stitch', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([const SewlectTextField(label: 'Email', hint: 'you@example.com')]),
      size: const Size(360, 110),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await expectGolden('text_field_focused');
  });

  testWidgets('a leading icon and a trailing button', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      column([
        const SewlectTextField(
          label: 'Search by email',
          hint: 'Start of an email address',
          leadingIcon: SewlectIconName.search,
        ),
        SewlectTextField(
          label: 'Search by email',
          controller: TextEditingController(text: 'daniel@'),
          leadingIcon: SewlectIconName.search,
          trailing: SewlectIconButton.plain(
            icon: SewlectIconName.close,
            semanticLabel: 'Clear search',
            onPressed: () {},
          ),
        ),
      ]),
      size: const Size(360, 200),
    );
    await expectGolden('text_field_leading_icon');
  });

  testWidgets('only a field given a leading icon draws one', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        column([
          const SewlectTextField(label: 'Email'),
          const SewlectTextField(
            label: 'Search',
            leadingIcon: SewlectIconName.search,
          ),
        ]),
      ),
    );

    expect(find.byType(SewlectIcon), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(SewlectTextField, 'Search'),
        matching: find.byType(SewlectIcon),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a trailing widget is shown and can be pressed', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        column([
          SewlectTextField(
            label: 'Search',
            trailing: SewlectIconButton.plain(
              icon: SewlectIconName.close,
              semanticLabel: 'Clear search',
              onPressed: () => pressed++,
            ),
          ),
        ]),
      ),
    );

    await tester.tap(find.byType(SewlectIconButton));

    expect(pressed, 1);
  });

  testWidgets('the error is linked to the field for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        column([
          const SewlectTextField(
            label: 'Email',
            error: 'Enter a full email address.',
          ),
        ]),
      ),
    );
    final node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('Email'));
    expect(node.hint, contains('Enter a full email address.'));
    semantics.dispose();
  });

  testWidgets('password shows and hides its text', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        column([
          SewlectTextField.password(
            label: 'Password',
            showPasswordLabel: 'Show password',
            hidePasswordLabel: 'Hide password',
            controller: TextEditingController(text: 'secret'),
          ),
        ]),
      ),
    );
    bool obscured() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;

    expect(obscured(), isTrue);
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);

    await tester.tap(find.byType(SewlectIconButton));
    await tester.pump();

    expect(obscured(), isFalse);
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
  });
}
