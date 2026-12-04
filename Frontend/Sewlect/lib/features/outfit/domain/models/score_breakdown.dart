import 'package:freezed_annotation/freezed_annotation.dart';

part 'score_breakdown.freezed.dart';

@freezed
abstract class ScoreBreakdown with _$ScoreBreakdown {
  const factory({
    required double colorScore,
    required double layeringScore,
    required double structuredScore,
    required double embeddingScore,
    double? finalScore,
  }) = _ScoreBreakdown;
}
