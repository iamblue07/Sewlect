// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_replacements.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OutfitReplacements)
final outfitReplacementsProvider = OutfitReplacementsProvider._();

final class OutfitReplacementsProvider
    extends $NotifierProvider<OutfitReplacements, OutfitReplacement?> {
  OutfitReplacementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outfitReplacementsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outfitReplacementsHash();

  @$internal
  @override
  OutfitReplacements create() => OutfitReplacements();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutfitReplacement? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutfitReplacement?>(value),
    );
  }
}

String _$outfitReplacementsHash() =>
    r'2623bfc7477a7e29947f0fcd449987dad8f42a3a';

abstract class _$OutfitReplacements extends $Notifier<OutfitReplacement?> {
  OutfitReplacement? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OutfitReplacement?, OutfitReplacement?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OutfitReplacement?, OutfitReplacement?>,
              OutfitReplacement?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
