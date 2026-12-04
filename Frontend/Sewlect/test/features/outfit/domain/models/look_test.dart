import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_colour.dart';
import 'package:sewlect/features/outfit/domain/models/budget_standing.dart';
import 'package:sewlect/features/outfit/domain/models/look_summary.dart';
import 'package:sewlect/features/outfit/outfit.dart';

void main() {
  ProductDetail detail({
    List<String> colours = const [],
    List<String> styleTags = const [],
    String? material,
    String? occasion,
    String? season,
    String? formality,
  }) => ProductDetail(
    productId: 'p',
    colours: colours,
    styleTags: styleTags,
    material: material,
    occasion: occasion,
    season: season,
    formality: formality,
  );

  group('LookSummary', () {
    test('keeps the order, drops duplicates by case and limits', () {
      final summary = LookSummary.of([
        detail(
          colours: ['navy', 'White'],
          material: ' cotton ',
          occasion: 'work',
          season: 'summer',
        ),
        detail(
          colours: ['NAVY', 'tan', 'red', 'olive', 'black'],
          material: 'Cotton',
          occasion: 'Weekend',
          season: 'Summer',
        ),
        detail(material: 'linen', occasion: 'travel'),
        detail(material: 'wool', occasion: 'party'),
        detail(material: 'silk'),
      ]);

      expect(summary.palette, ['Navy', 'White', 'Tan', 'Red', 'Olive']);
      expect(summary.fabrics, ['Cotton', 'Linen', 'Wool']);
      expect(summary.occasions, ['Work', 'Weekend', 'Travel']);
      expect(summary.seasons, ['Summer']);
    });

    test('leaves out empty and missing fields', () {
      final summary = LookSummary.of([detail(material: '  '), detail()]);

      expect(summary.isEmpty, isTrue);
    });

    test('orders style tags by frequency, then first appearance', () {
      final summary = LookSummary.of([
        detail(styleTags: ['edgy', 'classic']),
        detail(styleTags: ['minimalist', 'Classic']),
        detail(styleTags: ['minimalist', 'preppy', 'casual']),
      ]);

      expect(summary.styleTags, ['Classic', 'Minimalist', 'Edgy', 'Preppy']);
    });

    test('breaks a formality tie head to toe', () {
      final summary = LookSummary.of([
        detail(formality: 'smart casual'),
        detail(formality: 'casual'),
      ]);

      expect(summary.dressCode, 'Smart casual');
    });
  });

  group('GarmentColour', () {
    final cases = {
      'navy blue': GarmentColour.navy,
      'light pink': GarmentColour.pink,
      'Off-White': GarmentColour.white,
      'DARK GREY': GarmentColour.grey,
      'multicolour': null,
      'clear': null,
    };
    for (final MapEntry(key: name, value: colour) in cases.entries) {
      test('reads $name', () => expect(GarmentColour.of(name), colour));
    }
  });

  group('BudgetStanding', () {
    BudgetStanding of(double total) =>
        BudgetStanding.of(total: total, budget: 200);

    test('is under, on or over with whole euros', () {
      expect(of(186), const BudgetStanding.under(14));
      expect(of(199.5), const BudgetStanding.onBudget());
      expect(of(200.9), const BudgetStanding.onBudget());
      expect(of(207.6), const BudgetStanding.over(8));
    });
  });
}
