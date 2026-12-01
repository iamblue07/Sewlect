import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/package_asset_bundle.dart';

void main() {
  test('registers the font and icon licences', () async {
    registerSewlectLicenses(bundle: PackageAssetBundle());

    final entries = await LicenseRegistry.licenses.toList();
    final byPackage = {
      for (final entry in entries)
        for (final package in entry.packages)
          package: entry.paragraphs.map((p) => p.text).join('\n'),
    };

    for (final font in ['Syne', 'Archivo', 'Inter']) {
      expect(byPackage[font], contains('SIL OPEN FONT LICENSE'));
    }
    expect(byPackage['Lucide'], contains('ISC License'));
  });
}
