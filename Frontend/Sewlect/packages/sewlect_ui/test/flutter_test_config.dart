import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/package_asset_bundle.dart';

const _fonts = [
  ('Syne', 'assets/fonts/syne/Syne-Variable.ttf'),
  ('Archivo', 'assets/fonts/archivo/Archivo-Variable.ttf'),
  ('Inter', 'assets/fonts/inter/Inter-Variable.ttf'),
];

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bundle = PackageAssetBundle();
  for (final (family, path) in _fonts) {
    final loader = FontLoader('packages/sewlect_ui/$family')
      ..addFont(bundle.load(path));
    await loader.load();
  }
  await testMain();
}
