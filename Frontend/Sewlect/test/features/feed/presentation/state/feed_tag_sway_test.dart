import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tag_sway.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  const motion = MotionSpec();
  late HangTagController shown;
  late HangTagController hidden;
  late List<double> shownPushes;
  late List<double> hiddenPushes;

  setUp(() {
    shown = HangTagController();
    hidden = HangTagController();
    shownPushes = [];
    hiddenPushes = [];
    shown.addListener(() => shownPushes.add(shown.lastPeak));
    hidden.addListener(() => hiddenPushes.add(hidden.lastPeak));
    addTearDown(shown.dispose);
    addTearDown(hidden.dispose);
  });

  Widget app(Widget child) => MaterialApp(
    theme: buildSewlectThemeData(),
    home: Material(child: child),
  );

  Future<void> pumpScroll(WidgetTester tester) => tester.pumpWidget(
    app(
      FeedTagSwayScope(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  FeedTagSway.maybeOf(context)!.show(shown);
                  return const SizedBox(height: 6000);
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> fling(WidgetTester tester, double dy, double speed) async {
    await tester.fling(find.byType(CustomScrollView), Offset(0, dy), speed);
    await tester.pumpAndSettle();
  }

  testWidgets('the end of a fling pushes the registered tags only', (
    tester,
  ) async {
    await pumpScroll(tester);

    await fling(tester, -300, 2000);

    expect(shownPushes, hasLength(1));
    expect(shownPushes.single, isNegative);
    expect(shownPushes.single.abs(), lessThanOrEqualTo(motion.tagSwayCap));
    expect(hiddenPushes, isEmpty);
  });

  testWidgets('the push is opposite to the motion', (tester) async {
    await pumpScroll(tester);
    await fling(tester, -300, 2000);

    await fling(tester, 300, 2000);

    expect(shownPushes, hasLength(2));
    expect(shownPushes.first.sign, isNot(shownPushes.last.sign));
  });

  testWidgets('a hard fling is capped', (tester) async {
    await pumpScroll(tester);

    await fling(tester, -300, 12000);

    expect(shownPushes.single.abs(), closeTo(motion.tagSwayCap, 0.001));
  });

  testWidgets('a slow drag does not sway the tags', (tester) async {
    await pumpScroll(tester);

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(shownPushes, isEmpty);
  });

  testWidgets('a tag that was hidden is no longer pushed', (tester) async {
    late FeedTagSway sway;
    await tester.pumpWidget(
      app(
        FeedTagSwayScope(
          child: Builder(
            builder: (context) {
              sway = FeedTagSway.maybeOf(context)!;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    sway
      ..show(shown)
      ..hide(shown)
      ..sway(2);

    expect(sway.visibleCount, 0);
    expect(shownPushes, isEmpty);
  });
}
