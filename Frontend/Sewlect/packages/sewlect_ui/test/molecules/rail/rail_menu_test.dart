import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const spec = RailSpec();

  Widget tile(Color color) => RailTile(
    photo: ProductPhoto(
      image: SwatchImage(color: color),
      fit: ProductPhotoFit.cover,
      fallbackIcon: SewlectIconName.top,
    ),
    priceLabel: '€39',
    semanticLabel: 'Piece, €39',
    onPressed: () {},
  );

  Widget scrollingRow({
    ScrollController? controller,
    VoidCallback? onPull,
    int tiles = 6,
  }) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 390,
      child: RailRow(
        title: 'Top',
        tinted: false,
        controller: controller,
        onOverscrollAtStart: onPull,
        children: [
          const RailBubble(label: 'AI', semanticLabel: 'AI', onPressed: null),
          for (var index = 0; index < tiles; index++)
            tile(const Color(0xFFC9DBFF)),
        ],
      ),
    ),
  );

  RailAiPanel panel({bool enabled = true}) => RailAiPanel(
    chips: [
      for (final label in ['More formal', 'More casual', 'Darker', 'Lighter'])
        SewlectChip.action(label: label, onPressed: enabled ? () {} : null),
    ],
    field: SewlectTextField(label: 'Describe it…', enabled: enabled),
    send: RailSendButton(
      semanticLabel: 'Refine',
      onPressed: enabled ? () {} : null,
    ),
  );

  group('snapping', () {
    testWidgets('a drag that ends mid-tile settles on a tile edge', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(controller: controller),
          disableAnimations: true,
        ),
      );
      final firstTile = spec.listStartPadding + spec.bubbleWidth + spec.itemGap;
      final stride = spec.pieceWidth + spec.itemGap;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();

      expect(
        controller.offset,
        closeTo(firstTile - spec.listStartPadding + stride, 0.5),
      );
    });

    testWidgets('the start and the end of the row are resting places', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(controller: controller),
          disableAnimations: true,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-2000, 0),
      );
      await tester.pumpAndSettle();

      expect(
        controller.offset,
        closeTo(controller.position.maxScrollExtent, 0.5),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(2000, 0),
      );
      await tester.pumpAndSettle();

      expect(controller.offset, 0);
    });

    testWidgets('a fling lands on an edge as well', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(controller: controller, tiles: 30),
          disableAnimations: true,
        ),
      );
      final firstEdge = spec.bubbleWidth + spec.itemGap;
      final stride = spec.pieceWidth + spec.itemGap;

      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(-200, 0),
        1000,
      );
      await tester.pumpAndSettle();

      final steps = (controller.offset - firstEdge) / stride;
      expect(controller.offset, greaterThan(0));
      expect(steps, closeTo(steps.roundToDouble(), 0.01));
    });
  });

  group('the pull past the start', () {
    testWidgets('a long pull calls back once', (tester) async {
      var pulls = 0;
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(onPull: () => pulls++),
          disableAnimations: true,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(200, 0),
      );
      await tester.pumpAndSettle();

      expect(pulls, 1);
    });

    testWidgets('a short pull does not call back', (tester) async {
      var pulls = 0;
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(onPull: () => pulls++),
          disableAnimations: true,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(30, 0),
      );
      await tester.pumpAndSettle();

      expect(pulls, 0);
    });

    testWidgets('scrolling back inside the row does not call back', (
      tester,
    ) async {
      var pulls = 0;
      await tester.pumpWidget(
        sewlectTestApp(
          scrollingRow(onPull: () => pulls++),
          disableAnimations: true,
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-150, 0),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(100, 0),
      );
      await tester.pumpAndSettle();

      expect(pulls, 0);
    });
  });

  group('the menu slot', () {
    Widget slot({required bool open}) => SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RailMenuSlot(
            open: open,
            panelWidth: 326,
            bubble: const RailBubble(
              label: 'AI',
              semanticLabel: 'AI',
              onPressed: null,
            ),
            panel: panel(),
          ),
        ],
      ),
    );

    testWidgets('is a bubble wide when closed and a panel wide when open', (
      tester,
    ) async {
      await tester.pumpWidget(
        sewlectTestApp(slot(open: false), disableAnimations: true),
      );

      expect(tester.getSize(find.byType(RailMenuSlot)).width, spec.bubbleWidth);
      expect(find.byType(RailBubble), findsOneWidget);
      expect(find.byType(RailAiPanel), findsNothing);

      await tester.pumpWidget(
        sewlectTestApp(slot(open: true), disableAnimations: true),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(RailMenuSlot)).width, 326);
      expect(find.byType(RailBubble), findsNothing);
      expect(find.byType(RailAiPanel), findsOneWidget);
    });

    testWidgets('grows sideways with motion on', (tester) async {
      await tester.pumpWidget(sewlectTestApp(slot(open: false)));
      await tester.pumpWidget(sewlectTestApp(slot(open: true)));
      await tester.pump(const Duration(milliseconds: 100));

      final width = tester.getSize(find.byType(RailMenuSlot)).width;
      expect(width, greaterThan(spec.bubbleWidth));
      expect(width, lessThan(326));

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(RailMenuSlot)).width, 326);
    });

    testWidgets('an instant close does not animate', (tester) async {
      await tester.pumpWidget(sewlectTestApp(slot(open: true)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        sewlectTestApp(
          SizedBox(
            height: 170,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RailMenuSlot(
                  open: false,
                  instant: true,
                  panelWidth: 326,
                  bubble: const RailBubble(
                    label: 'AI',
                    semanticLabel: 'AI',
                    onPressed: null,
                  ),
                  panel: panel(),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(RailMenuSlot)).width, spec.bubbleWidth);
      expect(find.byType(RailAiPanel), findsNothing);
    });
  });

  group('the panel', () {
    testWidgets('holds chips, a field and a send button', (tester) async {
      await tester.pumpWidget(
        sewlectTestApp(
          SizedBox(width: 326, height: 170, child: panel()),
          disableAnimations: true,
        ),
      );

      expect(find.text('Darker'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(RailSendButton), findsOneWidget);
    });

    testWidgets('its chip row scrolls on its own', (tester) async {
      await tester.pumpWidget(
        sewlectTestApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 200, height: 170, child: panel()),
          ),
          disableAnimations: true,
        ),
      );
      final before = tester.getTopLeft(find.text('More formal')).dx;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-80, 0),
      );
      await tester.pump();

      expect(tester.getTopLeft(find.text('More formal')).dx, lessThan(before));
    });

    testWidgets('the send button is announced as disabled when it is', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        sewlectTestApp(
          const Align(
            alignment: Alignment.topLeft,
            child: RailSendButton(semanticLabel: 'Refine', onPressed: null),
          ),
          disableAnimations: true,
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Refine')),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      semantics.dispose();
    });

    testWidgets('typing reaches the field', (tester) async {
      await tester.pumpWidget(
        sewlectTestApp(
          SizedBox(width: 326, height: 170, child: panel()),
          disableAnimations: true,
        ),
      );

      await tester.enterText(find.byType(TextField), 'navy');

      expect(find.text('navy'), findsOneWidget);
    });
  });

  group('the message and skeleton tiles', () {
    testWidgets('the message tile shows its text', (tester) async {
      await tester.pumpWidget(
        sewlectTestApp(
          const SizedBox(
            height: 100,
            child: RailMessageTile(message: 'Nothing matched'),
          ),
          disableAnimations: true,
        ),
      );

      expect(find.text('Nothing matched'), findsOneWidget);
    });

    testWidgets('the skeleton tile announces the busy label once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        sewlectTestApp(
          const SizedBox(
            height: 100,
            child: Row(
              children: [
                RailSkeletonTile(busyLabel: 'Finding new pieces'),
                RailSkeletonTile(),
              ],
            ),
          ),
          disableAnimations: true,
        ),
      );

      expect(find.bySemanticsLabel('Finding new pieces'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('goldens', () {
    testWidgets('the panel, enabled and disabled', tags: goldenTag, (
      tester,
    ) async {
      await pumpGolden(
        tester,
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 326, height: 160, child: panel()),
              const SizedBox(height: 12),
              SizedBox(width: 326, height: 160, child: panel(enabled: false)),
            ],
          ),
        ),
        size: const Size(350, 360),
        disableAnimations: true,
      );

      await expectGolden('rail_ai_panel');
    });

    testWidgets('a rail with the panel open', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        RailRow(
          title: 'Change the top',
          tinted: false,
          height: 200,
          trailing: const SewlectChip.removable(
            label: '“Darker”',
            semanticLabel: 'Clear refinement: Darker',
            onPressed: null,
          ),
          children: [
            RailMenuSlot(
              open: true,
              panelWidth: 326,
              bubble: const RailBubble(
                label: 'AI',
                semanticLabel: 'AI',
                onPressed: null,
              ),
              panel: panel(),
            ),
            tile(const Color(0xFFC9DBFF)),
            tile(const Color(0xFF6FD3FF)),
          ],
        ),
        size: const Size(390, 200),
        disableAnimations: true,
      );

      await expectGolden('rail_panel_open');
    });

    testWidgets('the message tile and the skeleton tiles', tags: goldenTag, (
      tester,
    ) async {
      await pumpGolden(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RailRow(
              title: 'Top',
              tinted: false,
              children: [
                const RailBubble(
                  label: 'AI',
                  semanticLabel: 'AI',
                  onPressed: null,
                ),
                tile(const Color(0xFFC9DBFF)),
                const RailMessageTile(
                  message: 'Nothing matched, try other words',
                ),
              ],
            ),
            RailRow(
              title: 'Top',
              tinted: true,
              children: [
                const RailBubble(
                  label: 'AI',
                  semanticLabel: 'AI',
                  onPressed: null,
                ),
                tile(const Color(0xFFC9DBFF)),
                for (var index = 0; index < 3; index++)
                  const RailSkeletonTile(),
              ],
            ),
          ],
        ),
        size: const Size(390, 280),
        disableAnimations: true,
      );

      await expectGolden('rail_message_and_skeleton');
    });
  });
}
