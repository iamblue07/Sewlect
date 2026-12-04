// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_page_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OutfitPageController)
final outfitPageControllerProvider = OutfitPageControllerFamily._();

final class OutfitPageControllerProvider
    extends $AsyncNotifierProvider<OutfitPageController, OutfitPageState> {
  OutfitPageControllerProvider._({
    required OutfitPageControllerFamily super.from,
    required (String, Outfit?) super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'outfitPageControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outfitPageControllerHash();

  @override
  String toString() {
    return r'outfitPageControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  OutfitPageController create() => OutfitPageController();

  @override
  bool operator ==(Object other) {
    return other is OutfitPageControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outfitPageControllerHash() =>
    r'ff1d0773ed20004e77386b680aef2bf4690846d3';

final class OutfitPageControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          OutfitPageController,
          AsyncValue<OutfitPageState>,
          OutfitPageState,
          FutureOr<OutfitPageState>,
          (String, Outfit?)
        > {
  OutfitPageControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'outfitPageControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OutfitPageControllerProvider call(String outfitId, Outfit? initial) =>
      OutfitPageControllerProvider._(argument: (outfitId, initial), from: this);

  @override
  String toString() => r'outfitPageControllerProvider';
}

abstract class _$OutfitPageController extends $AsyncNotifier<OutfitPageState> {
  late final _$args = ref.$arg as (String, Outfit?);
  String get outfitId => _$args.$1;
  Outfit? get initial => _$args.$2;

  FutureOr<OutfitPageState> build(String outfitId, Outfit? initial);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<OutfitPageState>, OutfitPageState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OutfitPageState>, OutfitPageState>,
              AsyncValue<OutfitPageState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
