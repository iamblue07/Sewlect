import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';

part 'rail_refinement.freezed.dart';

@freezed
sealed class RefinementSource with _$RefinementSource {
  const factory quick({required QuickRefinement refinement}) =
      QuickRefinementSource;

  const factory described({required String text}) = DescribedRefinementSource;
}

@freezed
abstract class RailRefinement with _$RailRefinement {
  const factory({
    required int id,
    required RefinementSource source,
    required List<Alternative> alternatives,
    @Default(false) bool loading,
  }) = _RailRefinement;
}
