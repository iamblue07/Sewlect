import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sewlect_ui/src/foundations/sewlect_package.dart';

const _licenses = [
  ('Syne', 'assets/fonts/syne/OFL.txt'),
  ('Archivo', 'assets/fonts/archivo/OFL.txt'),
  ('Inter', 'assets/fonts/inter/OFL.txt'),
  ('Lucide', 'assets/icons/LUCIDE-LICENSE.txt'),
];

void registerSewlectLicenses({AssetBundle? bundle}) {
  final source = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    for (final (package, path) in _licenses) {
      yield LicenseEntryWithLineBreaks([
        package,
      ], await source.loadString('packages/$sewlectUiPackage/$path'));
    }
  });
}
