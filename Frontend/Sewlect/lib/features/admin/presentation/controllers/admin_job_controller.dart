import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_jobs_repository.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_jobs_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_models_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/progress_polling.dart';
import 'package:sewlect/features/admin/presentation/state/admin_job_state.dart';

part 'admin_job_controller.g.dart';

/// One job: its live progress, and cancelling or resuming it.
@Riverpod(retry: noAutomaticRetry)
class AdminJobController extends _$AdminJobController {
  late VisibleForeground _gate;
  ProgressPolling<AdminJob>? _polling;

  @override
  Future<AdminJobState> build(String id) async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final job = await ref.read(adminJobsRepositoryProvider).get(id);
    _follow(job);
    return AdminJobState(job: job);
  }

  /// Tells the controller whether the page is on screen.
  void setVisible({required bool visible}) {
    if (_gate.visible != visible) {
      _gate.visible = visible;
    }
  }

  Future<void> refresh() async {
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final job = await ref.read(adminJobsRepositoryProvider).get(id);
      _show(job);
    } on AppFailure catch (failure) {
      toasts.showFailure(failure);
    }
  }

  Future<void> cancel() => _act((repository) => repository.cancel(id));

  Future<void> resume() => _act((repository) => repository.resume(id));

  Future<void> _act(
    Future<AdminJob> Function(AdminJobsRepository repository) call,
  ) async {
    final current = state.value;
    if (current == null || current.acting) {
      return;
    }
    state = AsyncData(current.copyWith(acting: true));
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final job = await call(ref.read(adminJobsRepositoryProvider));
      if (!ref.mounted) {
        return;
      }
      _show(job);
      ref
        ..invalidate(adminOverviewControllerProvider)
        ..invalidate(adminJobsControllerProvider)
        ..invalidate(adminModelsControllerProvider);
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(current.copyWith(acting: false));
      toasts.showFailure(failure);
    }
  }

  void _show(AdminJob job) {
    if (!ref.mounted) {
      return;
    }
    state = AsyncData(AdminJobState(job: job));
    _follow(job);
  }

  void _follow(AdminJob job) {
    final polling = _polling ??= ProgressPolling<AdminJob>(
      foreground: _gate,
      fetch: () => ref.read(adminJobsRepositoryProvider).get(id),
      isFinished: (job) => job.status.settled,
      fingerprint: (job) => job.fingerprint,
      onResult: (job) {
        if (!ref.mounted) {
          return;
        }
        final acting = state.value?.acting ?? false;
        state = AsyncData(AdminJobState(job: job, acting: acting));
        if (job.status.settled) {
          ref
            ..invalidate(adminOverviewControllerProvider)
            ..invalidate(adminJobsControllerProvider)
            ..invalidate(adminModelsControllerProvider);
        }
      },
    );
    // ignore: cascade_invocations, the declaration is a null-aware assignment.
    polling.stop();
    if (job.status.active) {
      polling.start();
    }
  }
}
