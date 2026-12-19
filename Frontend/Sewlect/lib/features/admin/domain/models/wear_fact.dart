import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/wear_source.dart';

part 'wear_fact.freezed.dart';

/// One fact of a piece's wear profile: what it is now, where that came from,
/// and the values it may take for this kind of piece.
@freezed
abstract class WearFact with _$WearFact {
  const factory({
    required WearAttribute attribute,
    required List<String> options,
    String? value,
    WearSource? source,

    /// The judge's confidence, 0 to 1. Only a judged value has one.
    double? confidence,
  }) = _WearFact;
}
