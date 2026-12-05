// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'default_model_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(defaultModelRepository)
final defaultModelRepositoryProvider = DefaultModelRepositoryProvider._();

final class DefaultModelRepositoryProvider
    extends
        $FunctionalProvider<
          DefaultModelRepository,
          DefaultModelRepository,
          DefaultModelRepository
        >
    with $Provider<DefaultModelRepository> {
  DefaultModelRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultModelRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultModelRepositoryHash();

  @$internal
  @override
  $ProviderElement<DefaultModelRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DefaultModelRepository create(Ref ref) {
    return defaultModelRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DefaultModelRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DefaultModelRepository>(value),
    );
  }
}

String _$defaultModelRepositoryHash() =>
    r'ddf81caf6d13107bc47bef1ac73ec18d344e8144';
