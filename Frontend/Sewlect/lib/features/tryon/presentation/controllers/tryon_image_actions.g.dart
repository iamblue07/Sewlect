// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_image_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tryonImageActions)
final tryonImageActionsProvider = TryonImageActionsProvider._();

final class TryonImageActionsProvider
    extends
        $FunctionalProvider<
          TryonImageActions,
          TryonImageActions,
          TryonImageActions
        >
    with $Provider<TryonImageActions> {
  TryonImageActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tryonImageActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tryonImageActionsHash();

  @$internal
  @override
  $ProviderElement<TryonImageActions> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TryonImageActions create(Ref ref) {
    return tryonImageActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TryonImageActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TryonImageActions>(value),
    );
  }
}

String _$tryonImageActionsHash() => r'e9badf287b217f298b52002112a911ee68732d4b';
