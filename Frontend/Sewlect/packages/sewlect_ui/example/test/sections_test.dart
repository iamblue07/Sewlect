import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/gallery_app.dart';
import 'package:sewlect_gallery/gallery_controls.dart';
import 'package:sewlect_gallery/sections/account_section.dart';
import 'package:sewlect_gallery/sections/atoms_section.dart';
import 'package:sewlect_gallery/sections/brand_section.dart';
import 'package:sewlect_gallery/sections/foundations_section.dart';
import 'package:sewlect_gallery/sections/materials_section.dart';
import 'package:sewlect_gallery/sections/molecules_section.dart';
import 'package:sewlect_gallery/sections/search_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

void main() {
  const allOn = (
    enabled: false,
    busy: true,
    selected: true,
    fieldError: true,
    reducedMotion: true,
    blur: false,
  );

  final sections = <String, Widget Function(GalleryControls)>{
    'Foundations': (_) => const FoundationsSection(),
    'Materials': (_) => const MaterialsSection(),
    'Brand': (_) => const BrandSection(),
    'Atoms': (controls) => AtomsSection(controls: controls),
    'Molecules': (_) => const MoleculesSection(),
    'Search': (_) => const SearchSection(),
    'Account': (_) => const AccountSection(),
  };

  for (final MapEntry(key: name, value: build) in sections.entries) {
    for (final controls in [defaultGalleryControls, allOn]) {
      testWidgets('$name pumps without exceptions ($controls)', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildSewlectThemeData(blurEnabled: controls.blur),
            home: LightField(
              child: BackdropGroup(
                child: Material(
                  type: MaterialType.transparency,
                  child: ListView(children: [build(controls)]),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the gallery app starts', (tester) async {
    await tester.pumpWidget(const GalleryApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('Foundations'), findsOneWidget);
  });
}
