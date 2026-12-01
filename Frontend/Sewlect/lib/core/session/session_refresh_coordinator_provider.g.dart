// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_refresh_coordinator_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sessionRefreshCoordinator)
final sessionRefreshCoordinatorProvider = SessionRefreshCoordinatorProvider._();

final class SessionRefreshCoordinatorProvider
    extends
        $FunctionalProvider<
          SessionRefreshCoordinator,
          SessionRefreshCoordinator,
          SessionRefreshCoordinator
        >
    with $Provider<SessionRefreshCoordinator> {
  SessionRefreshCoordinatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionRefreshCoordinatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionRefreshCoordinatorHash();

  @$internal
  @override
  $ProviderElement<SessionRefreshCoordinator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SessionRefreshCoordinator create(Ref ref) {
    return sessionRefreshCoordinator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionRefreshCoordinator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionRefreshCoordinator>(value),
    );
  }
}

String _$sessionRefreshCoordinatorHash() =>
    r'780bfc7b9c42bfc96339e1c458bc26e69b6e9236';
