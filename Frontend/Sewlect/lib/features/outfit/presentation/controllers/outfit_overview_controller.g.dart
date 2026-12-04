// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_overview_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OutfitOverviewController)
final outfitOverviewControllerProvider = OutfitOverviewControllerFamily._();

final class OutfitOverviewControllerProvider
    extends $AsyncNotifierProvider<OutfitOverviewController, Outfit> {
  OutfitOverviewControllerProvider._({
    required OutfitOverviewControllerFamily super.from,
    required (String, Outfit?) super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'outfitOverviewControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$outfitOverviewControllerHash();

  @override
  String toString() {
    return r'outfitOverviewControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  OutfitOverviewController create() => OutfitOverviewController();

  @override
  bool operator ==(Object other) {
    return other is OutfitOverviewControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$outfitOverviewControllerHash() =>
    r'b8fc2f3c458cb2487a642767817918d84de79525';

final class OutfitOverviewControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          OutfitOverviewController,
          AsyncValue<Outfit>,
          Outfit,
          FutureOr<Outfit>,
          (String, Outfit?)
        > {
  OutfitOverviewControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'outfitOverviewControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OutfitOverviewControllerProvider call(String outfitId, Outfit? initial) =>
      OutfitOverviewControllerProvider._(
        argument: (outfitId, initial),
        from: this,
      );

  @override
  String toString() => r'outfitOverviewControllerProvider';
}

abstract class _$OutfitOverviewController extends $AsyncNotifier<Outfit> {
  late final _$args = ref.$arg as (String, Outfit?);
  String get outfitId => _$args.$1;
  Outfit? get initial => _$args.$2;

  FutureOr<Outfit> build(String outfitId, Outfit? initial);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Outfit>, Outfit>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Outfit>, Outfit>,
              AsyncValue<Outfit>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
