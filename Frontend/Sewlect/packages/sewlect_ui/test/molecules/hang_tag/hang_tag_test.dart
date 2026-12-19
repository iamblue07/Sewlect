import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const swing = HangTagSpec();

  Widget tags() => const Padding(
    padding: EdgeInsets.all(24),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
        HangTag(price: 1249.5, caption: '5 pieces', rotation: -2),
      ],
    ),
  );

  double angleOf(WidgetTester tester, Finder tag) {
    final transform = tester.widget<Transform>(
      find.descendant(of: tag, matching: find.byType(Transform)).first,
    );
    return math.asin(transform.transform.storage[1]) * 180 / math.pi;
  }

  testWidgets('with and without a match', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      tags(),
      size: const Size(340, 190),
      disableAnimations: true,
    );

    await expectGolden('hang_tag');
  });

  testWidgets('the ring is hidden without a match', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces'),
        disableAnimations: true,
      ),
    );

    expect(find.byType(MatchRing), findsNothing);
    expect(find.text('3 pieces'), findsOneWidget);
  });

  testWidgets('it announces the price, the match and the caption', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
        disableAnimations: true,
      ),
    );

    final label = tester
        .getSemantics(
          find
              .descendant(
                of: find.byType(HangTag),
                matching: find.byType(MergeSemantics),
              )
              .first,
        )
        .label;

    expect(label, contains('€187'));
    expect(find.bySemanticsLabel('88%'), findsOneWidget);
    expect(label, contains('match · 4 pieces'));
    semantics.dispose();
  });

  Offset eyeletOf(WidgetTester tester) {
    final tag = tester.renderObject<RenderBox>(
      find
          .descendant(
            of: find
                .descendant(
                  of: find.byType(HangTag),
                  matching: find.byType(Transform),
                )
                .first,
            matching: find.byType(SizedBox),
          )
          .first,
    );
    return tag.localToGlobal(Offset(swing.width / 2, swing.eyeletCenterY));
  }

  Future<double> peakAfterPush(
    WidgetTester tester, {
    required double rest,
  }) async {
    var peak = 0.0;
    for (var step = 0; step < 120; step++) {
      await tester.pump(const Duration(milliseconds: 10));
      peak = math.max(
        peak,
        (angleOf(tester, find.byType(HangTag)) - rest).abs(),
      );
    }
    return peak;
  }

  testWidgets('it starts at rest, then is pushed and settles', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', rotation: 1),
      ),
    );

    expect(angleOf(tester, find.byType(HangTag)), closeTo(1, 0.001));

    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(angleOf(tester, find.byType(HangTag)), isNot(closeTo(1, 0.01)));

    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(1, 0.01));
  });

  testWidgets('the first view pushes the tag to about five degrees', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(const HangTag(price: 99, caption: '3 pieces')),
    );

    final peak = await peakAfterPush(tester, rest: 0);

    expect(peak, closeTo(const MotionSpec().tagFirstViewPeak, 0.6));
  });

  testWidgets('the tag swings two to three times over about two seconds', (
    tester,
  ) async {
    await tester.pumpWidget(
      sewlectTestApp(const HangTag(price: 99, caption: '3 pieces')),
    );

    var crossings = 0;
    var previous = 0.0;
    for (var step = 0; step < 250; step++) {
      await tester.pump(const Duration(milliseconds: 10));
      final angle = angleOf(tester, find.byType(HangTag));
      if (previous != 0 && angle.sign != previous.sign && angle != 0) {
        crossings++;
      }
      if (angle != 0) {
        previous = angle;
      }
    }

    expect(crossings, inInclusiveRange(3, 6));
    expect(angleOf(tester, find.byType(HangTag)).abs(), lessThan(1));
  });

  testWidgets('the pivot is the eyelet, so the thread stays attached', (
    tester,
  ) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sewlectTestApp(
        // Loose, so the tag is its own width and the pivot is where it says.
        Align(
          alignment: Alignment.topLeft,
          child: HangTag(
            price: 99,
            caption: '3 pieces',
            swing: false,
            controller: controller,
          ),
        ),
      ),
    );
    final atRest = eyeletOf(tester);

    controller.push(5);
    for (var step = 0; step < 20; step++) {
      await tester.pump(const Duration(milliseconds: 25));
      expect(eyeletOf(tester).dx, closeTo(atRest.dx, 0.1));
      expect(eyeletOf(tester).dy, closeTo(atRest.dy, 0.1));
    }
    expect(angleOf(tester, find.byType(HangTag)).abs(), greaterThan(0.5));
  });

  testWidgets('a controller push is smaller on like than on first view', (
    tester,
  ) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sewlectTestApp(
        HangTag(
          price: 99,
          caption: '3 pieces',
          swing: false,
          controller: controller,
        ),
      ),
    );

    controller.push(const MotionSpec().tagLikePeak);
    final peak = await peakAfterPush(tester, rest: 0);

    expect(peak, closeTo(const MotionSpec().tagLikePeak, 0.5));
  });

  testWidgets('a push under reduced motion does nothing', (tester) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sewlectTestApp(
        HangTag(price: 99, caption: '3 pieces', controller: controller),
        disableAnimations: true,
      ),
    );

    controller.push(5);
    await tester.pump(const Duration(milliseconds: 100));

    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a controller detaches when the tag leaves', (tester) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sewlectTestApp(
        HangTag(price: 99, caption: '3 pieces', controller: controller),
      ),
    );
    expect(controller.attached, isTrue);

    await tester.pumpWidget(sewlectTestApp(const SizedBox.shrink()));

    expect(controller.attached, isFalse);
  });

  testWidgets('it does not swing under reduced motion', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', rotation: 1),
        disableAnimations: true,
      ),
    );

    await tester.pumpAndSettle();

    expect(angleOf(tester, find.byType(HangTag)), closeTo(1, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('swing: false keeps the tag still', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        const HangTag(price: 99, caption: '3 pieces', swing: false),
      ),
    );

    await tester.pumpAndSettle();

    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('it swings when asked later, and only once', (tester) async {
    Widget tag({required bool swing}) =>
        sewlectTestApp(HangTag(price: 99, caption: '3 pieces', swing: swing));

    await tester.pumpWidget(tag(swing: false));
    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));

    await tester.pumpWidget(tag(swing: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(angleOf(tester, find.byType(HangTag)).abs(), greaterThan(0.3));
    await tester.pumpAndSettle();
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.01));

    await tester.pumpWidget(tag(swing: false));
    await tester.pumpWidget(tag(swing: true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(angleOf(tester, find.byType(HangTag)), closeTo(0, 0.001));
  });

  testWidgets('the controller reports the swing as it moves', (tester) async {
    final controller = HangTagController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      sewlectTestApp(
        HangTag(
          price: 99,
          caption: '3 pieces',
          swing: false,
          rotation: 2,
          controller: controller,
        ),
      ),
    );
    expect(controller.swingDegrees.value, 0);

    controller.push(5);
    var widest = 0.0;
    for (var step = 0; step < 60; step++) {
      await tester.pump(const Duration(milliseconds: 10));
      widest = math.max(widest, controller.swingDegrees.value.abs());
    }

    expect(widest, greaterThan(2));
    await tester.pumpAndSettle();
    expect(controller.swingDegrees.value, closeTo(0, 0.01));
  });

  group('at large text', () {
    Future<void> pumpAt(
      WidgetTester tester,
      double scale,
      double width, {
      String caption = 'match · 4 pieces',
    }) => tester.pumpWidget(
      sewlectTestApp(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: HangTag(
                price: 187,
                percent: 88,
                caption: caption,
                swing: false,
              ),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );

    // A word only ever breaks mid-way when it is wider than its line.
    void expectNoWordBreaks(WidgetTester tester) {
      final caption = tester.renderObject<RenderParagraph>(
        find.text('match · 4 pieces'),
      );
      final width = caption.size.width;
      for (final word in ['match', '4', 'pieces']) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: caption.text.style),
          textDirection: TextDirection.ltr,
          textScaler: caption.textScaler,
        )..layout();
        expect(painter.width, lessThanOrEqualTo(width), reason: word);
      }
    }

    for (final scale in [1.0, 1.5, 2.0, 3.0]) {
      testWidgets('the caption keeps its words whole at $scale', (
        tester,
      ) async {
        await pumpAt(tester, scale, swing.width);

        expectNoWordBreaks(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the ring stacks above the caption when it cannot fit', (
      tester,
    ) async {
      await pumpAt(tester, 2, swing.width, caption: 'extraordinarily so');

      final ring = tester.getRect(find.byType(MatchRing));
      final caption = tester.getRect(find.text('extraordinarily so'));
      expect(caption.top, greaterThanOrEqualTo(ring.bottom));
    });

    testWidgets('the ring stays beside the caption at normal size', (
      tester,
    ) async {
      await pumpAt(tester, 1, swing.width);

      final ring = tester.getRect(find.byType(MatchRing));
      final caption = tester.getRect(find.text('match · 4 pieces'));
      expect(caption.left, greaterThanOrEqualTo(ring.right));
    });
  });

  testWidgets('the outline notches the top corners', (tester) async {
    const outline = HangTagOutline();
    const rect = Rect.fromLTWH(0, 0, 100, 100);
    final path = outline.outerPath(rect);

    expect(path.contains(const Offset(1, 1)), isFalse);
    expect(path.contains(const Offset(99, 1)), isFalse);
    expect(path.contains(const Offset(50, 1)), isTrue);
    expect(path.contains(const Offset(1, 50)), isTrue);
  });
}
