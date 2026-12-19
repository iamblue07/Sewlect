import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';

part 'wear_facts_state.freezed.dart';

/// The Fix facts sheet: a piece's profile, and the changes picked so far.
@freezed
abstract class WearFactsState with _$WearFactsState {
  const factory({
    required WearProfile profile,

    /// The facts picked but not saved yet, each with the value picked.
    @Default(<WearAttribute, String>{}) Map<WearAttribute, String> pending,
    @Default(false) bool saving,

    /// The server's reason for refusing the last save, shown in the sheet.
    ValidationFailure? refused,
  }) = _WearFactsState;

  const new _();

  /// What the sheet shows for [attribute]: the picked value, else the stored
  /// one.
  String? shownValue(WearAttribute attribute) =>
      pending[attribute] ??
      profile.facts
          .where((fact) => fact.attribute == attribute)
          .firstOrNull
          ?.value;
}
