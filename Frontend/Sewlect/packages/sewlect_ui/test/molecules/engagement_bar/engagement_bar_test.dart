import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget bar({
    bool liked = false,
    bool saved = false,
    int count = 12,
    VoidCallback? onLike,
    VoidCallback? onSave,
  }) => Padding(
    padding: const EdgeInsets.all(12),
    child: EngagementBar(
      liked: liked,
      saved: saved,
      likeCount: count,
      likeLabel: liked ? 'Unlike' : 'Like',
      saveLabel: saved ? 'Remove from saved' : 'Save',
      onLike: onLike,
      onSave: onSave,
    ),
  );

  void noop() {}

  testWidgets('off and on', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(onLike: noop, onSave: noop),
          bar(liked: true, saved: true, count: 13, onLike: noop, onSave: noop),
        ],
      ),
      size: const Size(220, 160),
      disableAnimations: true,
    );

    await expectGolden('engagement_bar');
  });

  testWidgets('vertical, with the count under the like', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(12),
        child: EngagementBar(
          axis: Axis.vertical,
          liked: true,
          saved: false,
          likeCount: 13,
          likeLabel: 'Unlike',
          saveLabel: 'Save',
          onLike: noop,
          onSave: noop,
        ),
      ),
      size: const Size(100, 190),
      disableAnimations: true,
    );

    await expectGolden('engagement_bar_vertical');
  });

  testWidgets('vertically the count sits under the like, then the save', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(
        EngagementBar(
          axis: Axis.vertical,
          liked: false,
          saved: false,
          likeCount: 12,
          likeLabel: 'Like',
          saveLabel: 'Save',
          onLike: noop,
          onSave: noop,
        ),
        disableAnimations: true,
      ),
    );

    final icons = find.byType(SewlectIcon);
    final heart = tester.getCenter(icons.first);
    final count = tester.getCenter(find.text('12'));
    final bookmark = tester.getCenter(icons.last);

    expect(count.dy, greaterThan(heart.dy));
    expect(count.dx, closeTo(heart.dx, 1));
    expect(bookmark.dy, greaterThan(count.dy));
  });

  Widget shareBar(VoidCallback onShare) => EngagementBar(
    liked: false,
    saved: false,
    likeCount: 12,
    likeLabel: 'Like',
    saveLabel: 'Save',
    shareLabel: 'Share outfit',
    onLike: noop,
    onSave: noop,
    onShare: onShare,
  );

  testWidgets('share is shown only with a callback', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(bar(onLike: noop, onSave: noop), disableAnimations: true),
    );
    expect(find.byType(SewlectIconButton), findsNothing);

    var shares = 0;
    await tester.pumpWidget(
      sewlectTestApp(shareBar(() => shares++), disableAnimations: true),
    );
    await tester.tap(find.byType(SewlectIconButton));

    expect(shares, 1);
    final size = tester.getSize(find.byType(SewlectIconButton));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  testWidgets('with share', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      Padding(padding: const EdgeInsets.all(12), child: shareBar(noop)),
      size: const Size(220, 80),
      disableAnimations: true,
    );

    await expectGolden('engagement_bar_share');
  });

  testWidgets('each toggle calls its own callback', (tester) async {
    var likes = 0;
    var saves = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        bar(onLike: () => likes++, onSave: () => saves++),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.text('12'));
    expect((likes, saves), (1, 0));

    await tester.tap(find.byType(SewlectPressable).last);
    expect((likes, saves), (1, 1));
  });

  testWidgets('null callbacks disable both toggles', (tester) async {
    await tester.pumpWidget(sewlectTestApp(bar(), disableAnimations: true));

    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Like'))),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('the toggles announce their state and the count', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        bar(liked: true, count: 13, onLike: noop, onSave: noop),
        disableAnimations: true,
      ),
    );

    final like = tester.getSemantics(
      find
          .descendant(
            of: find.byType(SewlectPressable).first,
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(like.getSemanticsData().label, contains('Unlike'));
    expect(like.getSemanticsData().label, contains('13'));
    expect(like, isSemantics(hasToggledState: true, isToggled: true));
    expect(
      tester.getSemantics(
        find
            .descendant(
              of: find.byType(SewlectPressable).last,
              matching: find.byType(Semantics),
            )
            .first,
      ),
      isSemantics(hasToggledState: true, isToggled: false),
    );
    semantics.dispose();
  });

  testWidgets('both toggles keep a 44 px touch target', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(bar(onLike: noop, onSave: noop), disableAnimations: true),
    );

    for (final element in find.byType(SewlectPressable).evaluate()) {
      final size = (element.renderObject! as RenderBox).size;
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
  });
}
