import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import 'package_asset_bundle.dart';

const goldenPixelRatio = 2.0;
const goldenTag = 'golden';

Widget sewlectTestApp(
  Widget child, {
  bool blurEnabled = true,
  bool disableAnimations = false,
}) {
  return DefaultAssetBundle(
    bundle: PackageAssetBundle(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildSewlectThemeData(blurEnabled: blurEnabled),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: LightField(
        child: BackdropGroup(
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
  );
}

Future<void> pumpGolden(
  WidgetTester tester,
  Widget child, {
  required Size size,
  bool blurEnabled = true,
  bool disableAnimations = false,
  bool animating = false,
}) async {
  tester.view
    ..physicalSize = size * goldenPixelRatio
    ..devicePixelRatio = goldenPixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    sewlectTestApp(
      child,
      blurEnabled: blurEnabled,
      disableAnimations: disableAnimations,
    ),
  );
  await settleAssets(tester, animating: animating);
}

Future<void> settleAssets(WidgetTester tester, {bool animating = false}) async {
  for (var pass = 0; pass < 3; pass++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    if (animating) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }
}

Future<void> expectGolden(String name) => expectLater(
  find.byType(LightField),
  matchesGoldenFile('goldens/$name.png'),
);
