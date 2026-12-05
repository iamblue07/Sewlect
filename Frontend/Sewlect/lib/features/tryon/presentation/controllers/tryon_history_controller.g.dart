// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TryonHistoryController)
final tryonHistoryControllerProvider = TryonHistoryControllerProvider._();

final class TryonHistoryControllerProvider
    extends $AsyncNotifierProvider<TryonHistoryController, TryonHistoryState> {
  TryonHistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'tryonHistoryControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tryonHistoryControllerHash();

  @$internal
  @override
  TryonHistoryController create() => TryonHistoryController();
}

String _$tryonHistoryControllerHash() =>
    r'9ee5b7d13f33b83d0646cb47fdf932b09f4472de';

abstract class _$TryonHistoryController
    extends $AsyncNotifier<TryonHistoryState> {
  FutureOr<TryonHistoryState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<TryonHistoryState>, TryonHistoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<TryonHistoryState>, TryonHistoryState>,
              AsyncValue<TryonHistoryState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
