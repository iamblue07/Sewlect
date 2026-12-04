// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interaction_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(interactionRepository)
final interactionRepositoryProvider = InteractionRepositoryProvider._();

final class InteractionRepositoryProvider
    extends
        $FunctionalProvider<
          InteractionRepository,
          InteractionRepository,
          InteractionRepository
        >
    with $Provider<InteractionRepository> {
  InteractionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interactionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interactionRepositoryHash();

  @$internal
  @override
  $ProviderElement<InteractionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InteractionRepository create(Ref ref) {
    return interactionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InteractionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InteractionRepository>(value),
    );
  }
}

String _$interactionRepositoryHash() =>
    r'631b555ce712596d341f748de7eb72f471d0a1f4';
