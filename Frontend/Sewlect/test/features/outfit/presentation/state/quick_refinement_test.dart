import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';
import 'package:sewlect/features/outfit/presentation/widgets/quick_refinement_presentation.dart';

import '../../../../helpers/test_l10n.dart';

void main() {
  group('the catalogue', () {
    test('every role has four to six chips and ends with Cheaper', () {
      for (final role in GarmentRole.values) {
        final set = QuickRefinement.forRole(role);
        expect(set.length, inInclusiveRange(4, 6), reason: role.name);
        expect(set.last, QuickRefinement.cheaper, reason: role.name);
        expect(
          set.where((chip) => chip == QuickRefinement.cheaper),
          hasLength(1),
          reason: role.name,
        );
      }
    });

    test('Cheaper is the only chip that sends no prompt', () {
      for (final chip in QuickRefinement.values) {
        final prompt = chip.prompt(role: GarmentRole.top, pieceName: 'Shirt');
        expect(prompt == null, chip == QuickRefinement.cheaper);
        expect(chip.isLocal, chip == QuickRefinement.cheaper);
      }
    });

    test('every chip has a label', () {
      for (final chip in QuickRefinement.values) {
        expect(chip.label(testL10n), isNotEmpty);
      }
    });
  });

  group('prompts', () {
    test('a filled slot uses the modifier and the current piece name', () {
      expect(
        QuickRefinement.darker.prompt(
          role: GarmentRole.top,
          pieceName: 'Slim cotton shirt in light blue',
        ),
        'darker than: Slim cotton shirt in light blue',
      );
    });

    test('an empty slot uses the modifier and the role', () {
      expect(
        QuickRefinement.darker.prompt(role: GarmentRole.outerwear),
        'a dark outerwear piece',
      );
      expect(
        QuickRefinement.smaller.prompt(role: GarmentRole.accessory),
        'a small accessory piece',
      );
    });

    test('a piece without a usable name falls back to the role', () {
      expect(
        QuickRefinement.lighter.prompt(role: GarmentRole.top, pieceName: ' '),
        'a light top piece',
      );
    });

    test('a very long piece name is shortened, the prompt stays valid', () {
      final prompt = QuickRefinement.moreFormal.prompt(
        role: GarmentRole.top,
        pieceName: 'x' * 5000,
      )!;

      expect(RefinePrompt.validate(prompt), isNull);
    });
  });
}
