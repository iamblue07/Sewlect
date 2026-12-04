import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/outfit/presentation/widgets/tryon_visibility.dart';
import 'package:sewlect/features/tryon/tryon.dart';

class _SpyController extends TryonController {
  new(this.told);

  final List<bool> told;

  @override
  TryonState build(String outfitId) => const TryonState();

  @override
  void setVisible({required bool visible}) => told.add(visible);
}

void main() {
  testWidgets('tells the controller only when visibility changes', (
    tester,
  ) async {
    final told = <bool>[];

    Future<void> pump({required bool enabled, String child = 'a'}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tryonControllerProvider.overrideWith2((_) => _SpyController(told)),
          ],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TickerMode(
              enabled: enabled,
              child: TryonVisibility(outfitId: 'o1', child: Text(child)),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pump(enabled: true);
    await pump(enabled: true, child: 'b');
    expect(told, [true]);

    await pump(enabled: false);
    expect(told, [true, false]);
  });
}
