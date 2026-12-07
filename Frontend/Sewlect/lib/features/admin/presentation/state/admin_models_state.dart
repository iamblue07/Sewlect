import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';

part 'admin_models_state.freezed.dart';

@freezed
abstract class AdminModelsState with _$AdminModelsState {
  const factory({
    required AdminModels models,
    @Default(false) bool busy,

    /// A job is writing embeddings, so the server refuses to swap them.
    @Default(false) bool embeddingJobRunning,
  }) = _AdminModelsState;
}
