import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/poller.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/share/share_sheet_provider.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/data/repositories/photo_gallery_provider.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_image_repository_provider.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_image.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_status.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_phase.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_state.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_tuning.dart';

part 'tryon_controller.g.dart';

@riverpod
class TryonController extends _$TryonController {
  late VisibleForeground _gate;
  StreamSubscription<TryonStatus>? _polling;
  int _failures = 0;
  String? _resultRequestId;
  bool _resultRefreshed = false;
  bool _refreshingResult = false;
  bool _frontRefreshed = false;
  bool _loadingFront = false;
  bool _lastFresh = false;

  @override
  TryonState build(String outfitId) {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    _failures = 0;
    _resultRequestId = null;
    _resultRefreshed = false;
    _refreshingResult = false;
    _frontRefreshed = false;
    _loadingFront = false;
    _lastFresh = false;
    ref.onDispose(() {
      _stopPolling();
      gate.dispose();
    });
    unawaited(Future<void>(_open));
    return const TryonState();
  }

  Future<void> start({bool fresh = false}) async {
    if (state.submitting) {
      return;
    }
    _lastFresh = fresh;
    state = state.copyWith(submitting: true);
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final status = await ref
          .read(tryonRepositoryProvider)
          .submit(outfitId, fresh: fresh);
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(submitting: false);
      _show(status);
    } on AppFailure catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(submitting: false);
      toasts.showFailure(error);
      if (error is! RateLimitedFailure) {
        return;
      }
    }
    await loadQuota();
  }

  Future<void> retry() => start(fresh: _lastFresh);

  Future<void> loadQuota() async {
    if (!ref.mounted) {
      return;
    }
    try {
      final quota = await ref.read(tryonRepositoryProvider).quota();
      if (ref.mounted) {
        state = state.copyWith(quota: quota);
      }
    } on AppFailure {
      if (ref.mounted) {
        state = state.copyWith(quota: null);
      }
    }
  }

  void setVisible({required bool visible}) {
    if (_gate.visible != visible) {
      _gate.visible = visible;
    }
  }

  void retryPoll() {
    if (state.phase case TryonRendering(:final status)) {
      state = state.copyWith(pollError: null);
      _startPolling(status.requestId);
    }
  }

  Future<void> resultImageUnavailable(Uri url) async {
    final status = _completed;
    if (status == null ||
        status.resultImageUrl != url ||
        _refreshingResult ||
        state.resultImageFailed) {
      return;
    }
    if (_resultRefreshed) {
      state = state.copyWith(resultImageFailed: true);
      return;
    }
    _resultRefreshed = true;
    _refreshingResult = true;
    try {
      await _refetchResult(status.requestId);
    } on AppFailure {
      if (ref.mounted) {
        state = state.copyWith(resultImageFailed: true);
      }
    } finally {
      _refreshingResult = false;
    }
  }

  Future<void> loadFrontPhoto() async {
    if (state.frontPhotoUrl == null) {
      await _fetchFrontPhoto();
    }
  }

  Future<void> frontPhotoUnavailable(Uri url) async {
    if (_frontRefreshed || state.frontPhotoUrl != url) {
      return;
    }
    _frontRefreshed = true;
    await _fetchFrontPhoto();
  }

  Future<void> save() async {
    final status = _completed;
    if (status == null || state.saving) {
      return;
    }
    state = state.copyWith(saving: true);
    final toasts = ref.read(toastControllerProvider.notifier);
    final gallery = ref.read(photoGalleryProvider);
    final image = await _download(status);
    if (image != null) {
      try {
        await gallery.save(
          image.bytes,
          name: 'sewlect-tryon-${status.requestId}',
        );
        toasts.show((l10n) => l10n.tryonSaved);
      } on AppFailure {
        toasts.show((l10n) => l10n.tryonSaveFailed, tone: ToastTone.error);
      }
    }
    if (ref.mounted) {
      state = state.copyWith(saving: false);
    }
  }

  Future<void> share({required String text, required String subject}) async {
    final status = _completed;
    if (status == null || state.sharing) {
      return;
    }
    state = state.copyWith(sharing: true);
    final toasts = ref.read(toastControllerProvider.notifier);
    final sheet = ref.read(shareSheetProvider);
    final image = await _download(status);
    if (image != null) {
      try {
        await sheet.shareFile(
          bytes: image.bytes,
          name: 'sewlect-tryon.${_extensionFor(image.mimeType)}',
          mimeType: image.mimeType,
          text: text,
          subject: subject,
        );
      } on AppFailure catch (error) {
        toasts.showFailure(error);
      }
    }
    if (ref.mounted) {
      state = state.copyWith(sharing: false);
    }
  }

  static String _extensionFor(String mimeType) => switch (mimeType) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    _ => 'jpg',
  };

  TryonStatus? get _completed => switch (state.phase) {
    TryonComplete(:final status) => status,
    _ => null,
  };

  Future<void> _open() async {
    if (!ref.mounted) {
      return;
    }
    TryonStatus? status;
    try {
      status = await ref.read(tryonRepositoryProvider).latest(outfitId);
    } on AppFailure {
      status = null;
    }
    if (!ref.mounted || state.phase is! TryonChecking) {
      return;
    }
    if (status == null) {
      state = state.copyWith(phase: const TryonPhase.none());
    } else {
      _show(status);
    }
  }

  void _show(TryonStatus status) {
    _stopPolling();
    if (status.requestId != _resultRequestId) {
      _resultRequestId = status.requestId;
      _resultRefreshed = false;
    }
    state = state.copyWith(
      phase: TryonPhase.of(status),
      pollError: null,
      resultImageFailed: false,
    );
    if (status.inFlight) {
      _startPolling(status.requestId);
    }
  }

  void _startPolling(String requestId) {
    _stopPolling();
    _failures = 0;
    _polling = Poller(foreground: _gate)
        .poll<TryonStatus>(
          fetch: () => _pollOnce(requestId),
          isTerminal: (status) => !status.inFlight,
          cadence: TryonTuning.cadence,
        )
        .listen(
          _onPolled,
          onError: (Object error) {
            if (error is TimedOutFailure && ref.mounted) {
              _startPolling(requestId);
            }
          },
        );
  }

  void _stopPolling() {
    unawaited(_polling?.cancel());
    _polling = null;
  }

  Future<TryonStatus> _pollOnce(String requestId) async {
    try {
      final status = await ref.read(tryonRepositoryProvider).status(requestId);
      _failures = 0;
      return status;
    } on AppFailure catch (error) {
      _failures++;
      if (ref.mounted && _failures >= TryonTuning.failuresBeforeError) {
        state = state.copyWith(pollError: error);
      }
      throw const AppFailure.unavailable();
    }
  }

  void _onPolled(TryonStatus status) {
    if (!ref.mounted) {
      return;
    }
    if (status.inFlight) {
      state = state.copyWith(
        phase: TryonPhase.rendering(status),
        pollError: null,
      );
    } else {
      _show(status);
    }
  }

  Future<TryonStatus> _refetchResult(String requestId) async {
    final status = await ref.read(tryonRepositoryProvider).status(requestId);
    if (ref.mounted && _completed?.requestId == requestId) {
      state = state.copyWith(phase: TryonPhase.of(status));
    }
    return status;
  }

  Future<TryonImage?> _download(TryonStatus status) async {
    final images = ref.read(tryonImageRepositoryProvider);
    final toasts = ref.read(toastControllerProvider.notifier);
    var refetched = false;
    var url = status.resultImageUrl;
    while (url != null) {
      try {
        return await images.download(url);
      } on ForbiddenFailure catch (error) {
        if (!ref.mounted) {
          return null;
        }
        if (refetched) {
          state = state.copyWith(resultImageFailed: true);
          toasts.showFailure(error);
          return null;
        }
        refetched = true;
        try {
          url = (await _refetchResult(status.requestId)).resultImageUrl;
        } on AppFailure catch (error) {
          toasts.showFailure(error);
          return null;
        }
      } on AppFailure catch (error) {
        toasts.showFailure(error);
        return null;
      }
    }
    return null;
  }

  Future<void> _fetchFrontPhoto() async {
    if (_loadingFront || !ref.mounted) {
      return;
    }
    _loadingFront = true;
    try {
      final photos = await ref.read(bodyPhotoRepositoryProvider).list();
      final front = photos
          .where((photo) => photo.type == PhotoType.front)
          .firstOrNull;
      if (ref.mounted && front != null) {
        state = state.copyWith(frontPhotoUrl: front.downloadUrl);
      }
    } on AppFailure {
      return;
    } finally {
      _loadingFront = false;
    }
  }
}
