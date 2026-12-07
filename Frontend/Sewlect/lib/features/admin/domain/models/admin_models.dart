import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';

part 'admin_models.freezed.dart';

@freezed
abstract class ModelChoice with _$ModelChoice {
  const factory({
    required ModelRole role,
    required String activeModel,
    required bool selectable,
    required List<String> allowedModels,
  }) = _ModelChoice;
}

/// The embedding model being filled in the background, if there is one.
@freezed
abstract class EmbeddingShadow with _$EmbeddingShadow {
  const factory({
    required bool previousActive,
    required int filled,
    required int total,
    required bool indexReady,
    required bool complete,
    String? model,
  }) = _EmbeddingShadow;

  const new _();

  bool get exists => model != null;

  double get progress =>
      total <= 0 ? 0 : (filled / total).clamp(0, 1).toDouble();

  /// Switching needs every vector filled and the index built.
  bool get canActivate => exists && complete && indexReady && !previousActive;

  /// After an activation the old model's vectors wait here for a roll back.
  bool get canRollBack => exists && previousActive && complete && indexReady;
}

@freezed
abstract class AdminModels with _$AdminModels {
  const factory({
    required List<ModelChoice> roles,
    required String guardModel,
    required EmbeddingShadow shadow,
  }) = _AdminModels;

  const new _();

  ModelChoice? roleOf(ModelRole role) {
    for (final choice in roles) {
      if (choice.role == role) {
        return choice;
      }
    }
    return null;
  }
}
