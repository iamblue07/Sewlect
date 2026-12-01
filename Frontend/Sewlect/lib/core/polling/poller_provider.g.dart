// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poller_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(poller)
final pollerProvider = PollerProvider._();

final class PollerProvider extends $FunctionalProvider<Poller, Poller, Poller>
    with $Provider<Poller> {
  PollerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pollerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pollerHash();

  @$internal
  @override
  $ProviderElement<Poller> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Poller create(Ref ref) {
    return poller(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Poller value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Poller>(value),
    );
  }
}

String _$pollerHash() => r'3c47113a67038b17505adc86419f1239ce82c9db';
