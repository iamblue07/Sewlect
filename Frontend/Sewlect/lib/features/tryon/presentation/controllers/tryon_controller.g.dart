// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TryonController)
final tryonControllerProvider = TryonControllerFamily._();

final class TryonControllerProvider
    extends $NotifierProvider<TryonController, TryonState> {
  TryonControllerProvider._({
    required TryonControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'tryonControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tryonControllerHash();

  @override
  String toString() {
    return r'tryonControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TryonController create() => TryonController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TryonControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tryonControllerHash() => r'94a22210041f6264535cd4a92aca94bd5f23f00f';

final class TryonControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          TryonController,
          TryonState,
          TryonState,
          TryonState,
          String
        > {
  TryonControllerFamily._()
    : super(
        retry: null,
        name: r'tryonControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TryonControllerProvider call(String outfitId) =>
      TryonControllerProvider._(argument: outfitId, from: this);

  @override
  String toString() => r'tryonControllerProvider';
}

abstract class _$TryonController extends $Notifier<TryonState> {
  late final _$args = ref.$arg as String;
  String get outfitId => _$args;

  TryonState build(String outfitId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TryonState, TryonState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TryonState, TryonState>,
              TryonState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
