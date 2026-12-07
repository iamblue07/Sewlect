import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';

part 'admin_overview_controller.g.dart';

/// The console's numbers, models and system health.
@Riverpod(retry: noAutomaticRetry)
class AdminOverviewController extends _$AdminOverviewController {
  @override
  Future<AdminOverview> build() =>
      ref.read(adminOverviewRepositoryProvider).overview();

  /// Reads the overview again, keeping what is on screen if that fails.
  Future<void> refresh() async {
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final overview = await ref
          .read(adminOverviewRepositoryProvider)
          .overview();
      if (ref.mounted) {
        state = AsyncData(overview);
      }
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        toasts.showFailure(failure);
      }
    }
  }

  /// Shows the models as the server returned them after a change.
  void show(AdminModels models) {
    if (state.value case final overview?) {
      state = AsyncData(overview.copyWith(models: models));
    }
  }
}
