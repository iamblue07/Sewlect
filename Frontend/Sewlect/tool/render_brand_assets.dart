import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

const _launcherCanvas = 1024.0;
const _xxxhdpiScale = 4.0;
const _android12IconCanvasDp = 288.0;

void main() {
  testWidgets('renders the launcher icon sources from the mark', (
    tester,
  ) async {
    const colors = SewlectColors();
    await _render(
      tester,
      'launcher_legacy',
      _launcherCanvas,
      const SewlectMark(size: _launcherCanvas),
    );
    await _render(
      tester,
      'launcher_foreground',
      _launcherCanvas,
      const SewlectMark(size: _launcherCanvas, tile: false),
    );
    await _render(
      tester,
      'launcher_monochrome',
      _launcherCanvas,
      SewlectMark.monochrome(size: _launcherCanvas, color: colors.white),
    );
  });

  testWidgets('renders the splash sources from the mark', (tester) async {
    final markSize = const BrandSpec().launchMarkSize * _xxxhdpiScale;
    await _render(tester, 'splash_mark', markSize, SewlectMark(size: markSize));
    await _render(
      tester,
      'splash_mark_android12',
      _android12IconCanvasDp * _xxxhdpiScale,
      SewlectMark(size: markSize),
    );
  });
}

Future<void> _render(
  WidgetTester tester,
  String name,
  double canvas,
  Widget mark,
) async {
  final key = GlobalKey();
  tester.view
    ..physicalSize = Size.square(canvas)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: buildSewlectThemeData(),
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox.square(
              dimension: canvas,
              child: Center(child: mark),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('assets/brand/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
