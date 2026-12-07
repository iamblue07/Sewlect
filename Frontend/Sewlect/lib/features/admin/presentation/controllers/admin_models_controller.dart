import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_models_repository.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';

part 'admin_models_controller.g.dart';

/// Changes the live models. The state is true while a change is in flight.
@Riverpod(retry: noAutomaticRetry)
class AdminModelsController extends _$AdminModelsController {
  @override
  bool build() => false;

  Future<bool> select(ModelRole role, String model) =>
      _change((repository) => repository.select(role, model));

  Future<bool> activate() =>
      _change((repository) => repository.activateShadow());

  Future<bool> rollBack() => _change((repository) => repository.rollBack());

  Future<bool> discard() => _change((repository) => repository.discardShadow());

  Future<bool> _change(
    Future<AdminModels> Function(AdminModelsRepository repository) call,
  ) async {
    if (state) {
      return false;
    }
    state = true;
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final models = await call(ref.read(adminModelsRepositoryProvider));
      if (!ref.mounted) {
        return false;
      }
      ref.read(adminOverviewControllerProvider.notifier).show(models);
      return true;
    } on AppFailure catch (failure) {
      toasts.showAdminFailure(failure);
      return false;
    } finally {
      if (ref.mounted) {
        state = false;
      }
    }
  }
}
