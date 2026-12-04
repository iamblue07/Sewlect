// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_handoff_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stylistHandoff)
final stylistHandoffProvider = StylistHandoffProvider._();

final class StylistHandoffProvider
    extends $FunctionalProvider<StylistHandoff, StylistHandoff, StylistHandoff>
    with $Provider<StylistHandoff> {
  StylistHandoffProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stylistHandoffProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistHandoffHash();

  @$internal
  @override
  $ProviderElement<StylistHandoff> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StylistHandoff create(Ref ref) {
    return stylistHandoff(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StylistHandoff value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StylistHandoff>(value),
    );
  }
}

String _$stylistHandoffHash() => r'4718e2e8676e6e79ac97528d3371f723bfd88fa3';
