import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_image_actions.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_viewer_state.dart';

part 'tryon_viewer_controller.g.dart';

@riverpod
class TryonViewerController extends _$TryonViewerController {
  bool _refreshed = false;
  bool _refreshing = false;

  @override
  TryonViewerState build(TryonSummary summary) {
    _refreshed = false;
    _refreshing = false;
    return TryonViewerState(imageUrl: summary.imageUrl);
  }

  Future<void> imageUnavailable(Uri url) async {
    if (url != state.imageUrl || _refreshing || state.imageFailed) {
      return;
    }
    if (_refreshed) {
      state = state.copyWith(imageFailed: true);
      return;
    }
    _refreshed = true;
    _refreshing = true;
    try {
      await _refetch();
    } on AppFailure {
      if (ref.mounted) {
        state = state.copyWith(imageFailed: true);
      }
    } finally {
      _refreshing = false;
    }
  }

  Future<void> save() async {
    if (state.saving) {
      return;
    }
    state = state.copyWith(saving: true);
    await ref.read(tryonImageActionsProvider).save(_source());
    if (ref.mounted) {
      state = state.copyWith(saving: false);
    }
  }

  Future<void> share({String? text, String? subject}) async {
    if (state.sharing) {
      return;
    }
    state = state.copyWith(sharing: true);
    await ref
        .read(tryonImageActionsProvider)
        .share(_source(), text: text, subject: subject);
    if (ref.mounted) {
      state = state.copyWith(sharing: false);
    }
  }

  TryonImageSource _source() => TryonImageSource(
    requestId: summary.id,
    url: state.imageUrl,
    refresh: _refetch,
    onExpired: () => state = state.copyWith(imageFailed: true),
    isActive: () => ref.mounted,
  );

  Future<Uri?> _refetch() async {
    final status = await ref.read(tryonRepositoryProvider).status(summary.id);
    final url = status.resultImageUrl;
    if (ref.mounted && url != null) {
      state = state.copyWith(imageUrl: url, imageFailed: false);
    }
    return url;
  }
}
