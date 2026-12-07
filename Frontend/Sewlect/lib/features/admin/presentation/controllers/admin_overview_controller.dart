import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_jobs_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/progress_polling.dart';

part 'admin_overview_controller.g.dart';

/// The admin Overview. It follows the running jobs while the page is visible.
@Riverpod(retry: noAutomaticRetry)
class AdminOverviewController extends _$AdminOverviewController {
  late VisibleForeground _gate;
  ProgressPolling<AdminOverview>? _polling;
  final Set<String> _cancelling = {};
  final Set<String> _resuming = {};

  @override
  Future<AdminOverview> build() async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    _polling = null;
    _cancelling.clear();
    _resuming.clear();
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final overview = await ref.read(adminOverviewRepositoryProvider).overview();
    _follow(overview);
    return overview;
  }

  void setVisible({required bool visible}) {
    if (_gate.visible != visible) {
      _gate.visible = visible;
    }
  }

  /// Reads the overview again, keeping what is on screen if that fails.
  Future<void> refresh() async {
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final overview = await ref
          .read(adminOverviewRepositoryProvider)
          .overview();
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(overview);
      _follow(overview);
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        toasts.showFailure(failure);
      }
    }
  }

  bool isCancelling(String jobId) => _cancelling.contains(jobId);

  bool isResuming(String jobId) => _resuming.contains(jobId);

  Future<void> cancelJob(String jobId) => _actOn(
    jobId,
    _cancelling,
    () => ref.read(adminJobsRepositoryProvider).cancel(jobId),
  );

  Future<void> resumeJob(String jobId) => _actOn(
    jobId,
    _resuming,
    () => ref.read(adminJobsRepositoryProvider).resume(jobId),
  );

  Future<void> _actOn(
    String jobId,
    Set<String> inFlight,
    Future<Object?> Function() call,
  ) async {
    if (!inFlight.add(jobId)) {
      return;
    }
    ref.notifyListeners();
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      await call();
    } on AppFailure catch (failure) {
      toasts.showFailure(failure);
    } finally {
      inFlight.remove(jobId);
    }
    if (ref.mounted) {
      ref
        ..notifyListeners()
        ..invalidate(adminJobsControllerProvider);
      await refresh();
    }
  }

  void _follow(AdminOverview overview) {
    final polling = _polling ??= ProgressPolling<AdminOverview>(
      foreground: _gate,
      fetch: () => ref.read(adminOverviewRepositoryProvider).overview(),
      isFinished: (overview) => overview.jobs.isEmpty,
      fingerprint: (overview) =>
          overview.jobs.map((job) => job.fingerprint).join(';'),
      onResult: (overview) {
        if (ref.mounted) {
          state = AsyncData(overview);
        }
      },
    );
    // ignore: cascade_invocations, the declaration is a null-aware assignment.
    polling.stop();
    if (overview.jobs.isNotEmpty) {
      polling.start();
    }
  }
}
