// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StylistHistoryController)
final stylistHistoryControllerProvider = StylistHistoryControllerProvider._();

final class StylistHistoryControllerProvider
    extends
        $AsyncNotifierProvider<StylistHistoryController, StylistHistoryState> {
  StylistHistoryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'stylistHistoryControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistHistoryControllerHash();

  @$internal
  @override
  StylistHistoryController create() => StylistHistoryController();
}

String _$stylistHistoryControllerHash() =>
    r'3127ae0aab7645a5672ae1caf30f87bed9e2b9c1';

abstract class _$StylistHistoryController
    extends $AsyncNotifier<StylistHistoryState> {
  FutureOr<StylistHistoryState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<StylistHistoryState>, StylistHistoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StylistHistoryState>, StylistHistoryState>,
              AsyncValue<StylistHistoryState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
