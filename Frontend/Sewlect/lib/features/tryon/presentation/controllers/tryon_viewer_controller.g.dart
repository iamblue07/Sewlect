// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_viewer_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TryonViewerController)
final tryonViewerControllerProvider = TryonViewerControllerFamily._();

final class TryonViewerControllerProvider
    extends $NotifierProvider<TryonViewerController, TryonViewerState> {
  TryonViewerControllerProvider._({
    required TryonViewerControllerFamily super.from,
    required TryonSummary super.argument,
  }) : super(
         retry: null,
         name: r'tryonViewerControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tryonViewerControllerHash();

  @override
  String toString() {
    return r'tryonViewerControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TryonViewerController create() => TryonViewerController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonViewerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonViewerState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TryonViewerControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tryonViewerControllerHash() =>
    r'070d9ab1667f029b14ffa77a10166c075f265fe2';

final class TryonViewerControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          TryonViewerController,
          TryonViewerState,
          TryonViewerState,
          TryonViewerState,
          TryonSummary
        > {
  TryonViewerControllerFamily._()
    : super(
        retry: null,
        name: r'tryonViewerControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TryonViewerControllerProvider call(TryonSummary summary) =>
      TryonViewerControllerProvider._(argument: summary, from: this);

  @override
  String toString() => r'tryonViewerControllerProvider';
}

abstract class _$TryonViewerController extends $Notifier<TryonViewerState> {
  late final _$args = ref.$arg as TryonSummary;
  TryonSummary get summary => _$args;

  TryonViewerState build(TryonSummary summary);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TryonViewerState, TryonViewerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TryonViewerState, TryonViewerState>,
              TryonViewerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
