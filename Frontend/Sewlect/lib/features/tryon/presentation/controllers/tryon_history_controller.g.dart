// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The person's try-ons, newest first. A page whose image links expired is
/// read again, once.

@ProviderFor(TryonHistoryController)
final tryonHistoryControllerProvider = TryonHistoryControllerProvider._();

/// The person's try-ons, newest first. A page whose image links expired is
/// read again, once.
final class TryonHistoryControllerProvider
    extends
        $AsyncNotifierProvider<
          TryonHistoryController,
          PagedListState<TryonSummary>
        > {
  /// The person's try-ons, newest first. A page whose image links expired is
  /// read again, once.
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
    r'1abc5f52119f5d94e71eb58f750abb31af0ba989';

/// The person's try-ons, newest first. A page whose image links expired is
/// read again, once.

abstract class _$TryonHistoryController
    extends $AsyncNotifier<PagedListState<TryonSummary>> {
  FutureOr<PagedListState<TryonSummary>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PagedListState<TryonSummary>>,
              PagedListState<TryonSummary>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PagedListState<TryonSummary>>,
                PagedListState<TryonSummary>
              >,
              AsyncValue<PagedListState<TryonSummary>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
