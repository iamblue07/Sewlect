import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  const size = Size(360, 140);

  Widget framed(Widget child) => Center(
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );

  PieceRow row({
    String? detail,
    bool loading = false,
    bool withImage = true,
    VoidCallback? onPressed,
  }) => PieceRow(
    image: withImage ? const SwatchImage(color: Color(0xFFC9DBFF)) : null,
    fallbackIcon: SewlectIconName.top,
    overline: 'Top',
    title: 'Linen shirt',
    detail: detail,
    detailLoading: loading,
    price: 39,
    semanticLabel: 'Top, Linen shirt, €39',
    onPressed: onPressed ?? () {},
  );

  testWidgets('a piece row announces itself once and calls back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      sewlectTestApp(
        framed(row(onPressed: () => taps++)),
        disableAnimations: true,
      ),
    );

    await tester.tap(find.byType(PieceRow));

    expect(taps, 1);
    expect(find.bySemanticsLabel('Top, Linen shirt, €39'), findsOneWidget);
    semantics.dispose();
  });

  final rows = {
    'piece_row_loaded': row(detail: 'Navy · Linen · Relaxed'),
    'piece_row_loading': row(loading: true),
    'piece_row_fallback': row(withImage: false),
  };
  for (final MapEntry(key: name, value: widget) in rows.entries) {
    testWidgets('golden: $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        framed(widget),
        size: size,
        disableAnimations: true,
      );

      await expectGolden(name);
    });
  }

  testWidgets('golden: glass header', tags: goldenTag, (tester) async {
    await pumpGolden(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: GlassSurface(
          tier: GlassTier.floating,
          outline: BottomRoundedOutline(26),
          child: SizedBox(width: double.infinity, height: 96),
        ),
      ),
      size: size,
      disableAnimations: true,
    );

    await expectGolden('glass_header');
  });

  const marker = PriceTapeMarker(value: 200, label: '€200');
  const tapes = {
    'price_tape_3': PriceTape(
      segments: [39, 59, 89],
      startLabel: '€0',
      endLabel: '€187',
      semanticLabel: 'Price breakdown',
    ),
    'price_tape_3_pin': PriceTape(
      segments: [39, 59, 89],
      marker: marker,
      startLabel: '€0',
      endLabel: '€187',
      semanticLabel: 'Price breakdown',
    ),
    'price_tape_5': PriceTape(
      segments: [80, 39, 59, 89, 25],
      startLabel: '€0',
      endLabel: '€292',
      semanticLabel: 'Price breakdown',
    ),
    'price_tape_5_pin': PriceTape(
      segments: [80, 39, 59, 89, 25],
      marker: marker,
      startLabel: '€0',
      endLabel: '€292',
      semanticLabel: 'Price breakdown',
    ),
  };
  for (final MapEntry(key: name, value: widget) in tapes.entries) {
    testWidgets('golden: $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        framed(widget),
        size: size,
        disableAnimations: true,
      );

      await expectGolden(name);
    });
  }

  final small = {
    'fabric_swatch': const FabricSwatch(
      label: 'Navy',
      color: Color(0xFF1C2A55),
    ),
    'fabric_swatch_unknown': const FabricSwatch(label: 'Multicolour'),
    'spec_row': const SpecRow(label: 'Fabrics', value: Text('Linen, Cotton')),
    'section_header': const SewlectSectionHeader(
      title: 'The pieces',
      trailing: '4 pieces',
    ),
  };
  for (final MapEntry(key: name, value: widget) in small.entries) {
    testWidgets('golden: $name', tags: goldenTag, (tester) async {
      await pumpGolden(
        tester,
        framed(widget),
        size: size,
        disableAnimations: true,
      );

      await expectGolden(name);
    });
  }
}
