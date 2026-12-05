import 'package:freezed_annotation/freezed_annotation.dart';

part 'tryon_summary.freezed.dart';

@freezed
abstract class TryonSummary with _$TryonSummary {
  const factory({
    required String id,
    required Uri imageUrl,
    required DateTime completedAt,
    String? outfitId,
  }) = _TryonSummary;
}
