import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/state/wear_facts_state.dart';

part 'wear_facts_controller.g.dart';

/// One piece's wear facts in the Fix facts sheet. Nothing is saved until the
/// admin saves, and only the facts that changed are sent.
@Riverpod(retry: noAutomaticRetry)
class WearFactsController extends _$WearFactsController {
  @override
  Future<WearFactsState> build(String productId) async => WearFactsState(
    profile: await ref.read(adminWearFactsRepositoryProvider).get(productId),
  );

  /// Picks [value] for [attribute]. Picking the stored value again takes the
  /// change back.
  void pick(WearAttribute attribute, String value) {
    final current = state.value;
    if (current == null || current.saving) {
      return;
    }
    final stored = current.profile.facts
        .where((fact) => fact.attribute == attribute)
        .firstOrNull
        ?.value;
    final pending = {...current.pending};
    if (value == stored) {
      pending.remove(attribute);
    } else {
      pending[attribute] = value;
    }
    state = AsyncData(current.copyWith(pending: pending, refused: null));
  }

  /// Saves the picked facts. Returns whether they were saved; the sheet closes
  /// when they were.
  Future<bool> save() async {
    final current = state.value;
    if (current == null || current.saving || current.pending.isEmpty) {
      return false;
    }
    final toasts = ref.read(toastControllerProvider.notifier);
    state = AsyncData(current.copyWith(saving: true, refused: null));
    try {
      final profile = await ref
          .read(adminWearFactsRepositoryProvider)
          .set(productId, current.pending);
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData(WearFactsState(profile: profile));
      toasts.show((l10n) => l10n.wearFactsSaved);
      return true;
    } on ValidationFailure catch (failure) {
      _failed(current, refused: failure);
    } on AppFailure catch (failure) {
      _failed(current);
      toasts.showAdminFailure(failure);
    }
    return false;
  }

  void _failed(WearFactsState before, {ValidationFailure? refused}) {
    if (ref.mounted) {
      state = AsyncData(before.copyWith(saving: false, refused: refused));
    }
  }
}
