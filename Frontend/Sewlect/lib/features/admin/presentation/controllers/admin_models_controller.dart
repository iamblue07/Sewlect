import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_models_repository.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_models_state.dart';

part 'admin_models_controller.g.dart';

/// Which models are live, and the embedding model being swapped in.
@Riverpod(retry: noAutomaticRetry)
class AdminModelsController extends _$AdminModelsController {
  @override
  Future<AdminModelsState> build() => _load();

  Future<void> refresh() async {
    final current = state.value;
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final loaded = await _load();
      if (ref.mounted) {
        state = AsyncData(loaded);
      }
    } on AppFailure catch (failure) {
      if (ref.mounted && current != null) {
        toasts.showFailure(failure);
      }
    }
  }

  Future<AdminModelsState> _load() async {
    final jobRunning = _embeddingJobRunning();
    final models = await ref.read(adminModelsRepositoryProvider).models();
    return AdminModelsState(
      models: models,
      embeddingJobRunning: await jobRunning,
    );
  }

  /// A failure here is not worth failing the page for: the server still
  /// refuses a swap while a job runs.
  Future<bool> _embeddingJobRunning() async {
    try {
      final page = await ref.read(adminJobsRepositoryProvider).list();
      return page.items.any(
        (job) => job.status.active && job.kind.writesEmbeddings,
      );
    } on AppFailure {
      return false;
    }
  }

  Future<bool> select(ModelRole role, String model) =>
      _change((repository) => repository.select(role, model));

  Future<bool> activate() =>
      _change((repository) => repository.activateShadow());

  Future<bool> rollBack() => _change((repository) => repository.rollBack());

  Future<bool> discard() => _change((repository) => repository.discardShadow());

  Future<bool> _change(
    Future<AdminModels> Function(AdminModelsRepository repository) call,
  ) async {
    final current = state.value;
    if (current == null || current.busy) {
      return false;
    }
    state = AsyncData(current.copyWith(busy: true));
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final models = await call(ref.read(adminModelsRepositoryProvider));
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData(current.copyWith(models: models, busy: false));
      ref.invalidate(adminOverviewControllerProvider);
      return true;
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        state = AsyncData(current.copyWith(busy: false));
        toasts.showFailure(failure);
      }
      return false;
    }
  }
}
