import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const swatch = SwatchImage(color: Color(0xFFC9DBFF));

  Widget sized(Widget child) =>
      Center(child: SizedBox(width: 340, child: child));

  Widget column(List<Widget> children) => sized(
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final child in children) ...[child, const SizedBox(height: 12)],
      ],
    ),
  );

  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(sewlectTestApp(sized(child), disableAnimations: true));

  testWidgets('the avatar shows the initial and is labelled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Center(
        child: SewlectAvatar(name: ' jane', semanticLabel: 'Your avatar'),
      ),
    );

    expect(find.text('J'), findsOneWidget);
    expect(find.bySemanticsLabel('Your avatar'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a row answers taps unless disabled', (tester) async {
    var taps = 0;
    await pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SewlectListRow(label: 'On', onPressed: () => taps++),
          SewlectListRow(
            label: 'Off',
            enabled: false,
            onPressed: () => taps += 10,
          ),
        ],
      ),
    );

    await tester.tap(find.text('On'));
    await tester.tap(find.text('Off'));

    expect(taps, 1);
  });

  testWidgets('a busy photo slot ignores taps', (tester) async {
    var taps = 0;
    await pump(
      tester,
      SewlectPhotoSlot(
        title: 'Front',
        caption: 'Used for try-on',
        semanticLabel: 'Front photo',
        image: swatch,
        busy: true,
        busyLabel: 'Uploading photo',
        onPressed: () => taps++,
      ),
    );

    await tester.tap(find.text('Front'));

    expect(taps, 0);
  });

  testWidgets('a failing image reports once to the tile', (tester) async {
    var errors = 0;
    await pump(
      tester,
      SewlectImageTile(
        image: const FailingImage(),
        caption: '12 Nov',
        semanticLabel: 'Try-on from 12 November',
        onPressed: () {},
        onImageError: () => errors++,
      ),
    );
    await settleAssets(tester);

    expect(errors, 1);
  });

  testWidgets('the tile fills its frame from the top', (tester) async {
    await pump(
      tester,
      Center(
        child: SizedBox(
          width: 112,
          child: SewlectImageTile(
            image: swatch,
            caption: '12 Nov',
            semanticLabel: 'Try-on from 12 November',
            onPressed: () {},
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
    expect(image.alignment, Alignment.topCenter);
  });

  testWidgets('the tile is as tall as heightFor says', (tester) async {
    late double expected;
    await pump(
      tester,
      Center(
        child: SizedBox(
          width: 112,
          child: Builder(
            builder: (context) {
              expected = SewlectImageTile.heightFor(context, 112);
              return SewlectImageTile(
                image: swatch,
                caption: '12 Nov',
                semanticLabel: 'Try-on from 12 November',
                onPressed: () {},
              );
            },
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(SewlectImageTile)).height,
      lessThanOrEqualTo(expected),
    );
  });

  testWidgets('the page header goes back', (tester) async {
    final semantics = tester.ensureSemantics();
    var backs = 0;
    await pump(
      tester,
      SewlectPageHeader(
        title: 'Settings',
        backLabel: 'Back',
        onBack: () => backs++,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Back'));

    expect(backs, 1);
    semantics.dispose();
  });

  testWidgets('golden: rows and cards', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([
        const Row(
          children: [
            SewlectAvatar(
              name: 'Jane',
              semanticLabel: 'a',
              size: SewlectAvatarSize.small,
            ),
            SizedBox(width: 12),
            SewlectAvatar(name: 'Jane', semanticLabel: 'a'),
            SizedBox(width: 12),
            SewlectAvatar(
              name: 'Jane',
              semanticLabel: 'a',
              size: SewlectAvatarSize.large,
            ),
          ],
        ),
        SewlectSectionCard(
          title: 'Preferences',
          subtitle: 'Used for your feed',
          trailing: SewlectButton.text(
            label: 'See all',
            size: SewlectButtonSize.compact,
            onPressed: () {},
          ),
          child: Column(
            children: [
              SewlectListRow(
                label: 'Budget per outfit',
                value: '€ 150',
                onPressed: () {},
              ),
              const StitchSeam(),
              SewlectListRow(
                label: 'Catalog',
                value: 'Women',
                trailing: SewlectListRowTrailing.lock,
                onPressed: () {},
              ),
              const StitchSeam(),
              SewlectListRow(
                label: 'Stylist chats',
                leading: SewlectIconName.history,
                onPressed: () {},
              ),
              const StitchSeam(),
              SewlectListRow(
                label: 'Sign out',
                leading: SewlectIconName.logOut,
                trailing: SewlectListRowTrailing.none,
                onPressed: () {},
              ),
              const StitchSeam(),
              SewlectListRow(
                label: 'Signing out',
                leading: SewlectIconName.logOut,
                trailing: SewlectListRowTrailing.none,
                enabled: false,
                onPressed: () {},
              ),
              const SizedBox(height: 8),
              SewlectListRow(
                label: 'Delete account',
                tone: SewlectListRowTone.danger,
                onPressed: () {},
              ),
            ],
          ),
        ),
        SewlectButton.danger(label: 'Delete account', onPressed: () {}),
        SewlectPageHeader(title: 'Settings', backLabel: 'Back', onBack: () {}),
      ]),
      size: const Size(360, 760),
      disableAnimations: true,
    );

    await expectGolden('account_rows');
  });

  testWidgets('golden: photos and errors', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      column([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SewlectPhotoSlot(
                title: 'Front',
                caption: 'Used for try-on',
                semanticLabel: 'Front photo',
                image: swatch,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SewlectPhotoSlot(
                title: 'Front',
                caption: 'Uploading',
                semanticLabel: 'Front photo',
                image: swatch,
                busy: true,
                busyLabel: 'Uploading photo',
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SewlectPhotoSlot(
                title: 'Back',
                caption: 'Add a back photo',
                semanticLabel: 'Back photo',
                onPressed: () {},
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              child: SewlectImageTile(
                image: swatch,
                caption: '12 Nov',
                semanticLabel: 'Try-on from 12 November',
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            const SizedBox(width: 112, child: SewlectImageTile.skeleton()),
          ],
        ),
        SewlectErrorState(
          message: 'Check your connection and try again.',
          retryLabel: 'Try again',
          onRetry: () {},
          compact: true,
        ),
      ]),
      size: const Size(360, 640),
      disableAnimations: true,
    );

    await expectGolden('account_photos');
  });
}
