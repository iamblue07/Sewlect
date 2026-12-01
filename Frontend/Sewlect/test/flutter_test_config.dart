import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _fonts = [
  ('Syne', 'syne/Syne-Variable.ttf'),
  ('Archivo', 'archivo/Archivo-Variable.ttf'),
  ('Inter', 'inter/Inter-Variable.ttf'),
];

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, path) in _fonts) {
    final loader = FontLoader('packages/sewlect_ui/$family')
      ..addFont(rootBundle.load('packages/sewlect_ui/assets/fonts/$path'));
    await loader.load();
  }
  await testMain();
}
