import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';

part 'look_summary.freezed.dart';

@freezed
abstract class LookSummary with _$LookSummary {
  const factory({
    required List<String> palette,
    required List<String> fabrics,
    required List<String> occasions,
    required List<String> seasons,
    required List<String> styleTags,
    String? dressCode,
  }) = _LookSummary;

  factory of(List<ProductDetail> headToToe) => LookSummary(
    palette: _distinct([for (final detail in headToToe) ...detail.colours])
        .take(paletteLimit)
        .toList(),
    fabrics: _distinct([for (final detail in headToToe) detail.material])
        .take(fabricLimit)
        .toList(),
    occasions: _distinct([for (final detail in headToToe) detail.occasion])
        .take(occasionLimit)
        .toList(),
    seasons: _distinct([for (final detail in headToToe) detail.season]),
    dressCode: _byFrequency([for (final detail in headToToe) detail.formality])
        .firstOrNull,
    styleTags: _byFrequency([
      for (final detail in headToToe) ..._distinct(detail.styleTags),
    ]).take(styleTagLimit).toList(),
  );

  const new _();

  static const paletteLimit = 5;
  static const fabricLimit = 3;
  static const occasionLimit = 3;
  static const styleTagLimit = 4;

  bool get isEmpty =>
      palette.isEmpty &&
      fabrics.isEmpty &&
      occasions.isEmpty &&
      seasons.isEmpty &&
      styleTags.isEmpty &&
      dressCode == null;

  static String? clean(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty
        ? null
        : '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  static List<String> _distinct(Iterable<String?> values) {
    final seen = <String, String>{};
    for (final value in values) {
      if (clean(value) case final cleaned?) {
        seen.putIfAbsent(cleaned.toLowerCase(), () => cleaned);
      }
    }
    return seen.values.toList();
  }

  static List<String> _byFrequency(Iterable<String?> values) {
    final all = values.toList();
    final counts = <String, int>{};
    for (final value in all) {
      if (clean(value) case final cleaned?) {
        counts.update(
          cleaned.toLowerCase(),
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final ordered = _distinct(all).indexed.toList()
      ..sort((a, b) {
        final byCount = counts[b.$2.toLowerCase()]!.compareTo(
          counts[a.$2.toLowerCase()]!,
        );
        return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
      });
    return [for (final (_, value) in ordered) value];
  }
}
