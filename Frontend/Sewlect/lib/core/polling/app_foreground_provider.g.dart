// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_foreground_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appForeground)
final appForegroundProvider = AppForegroundProvider._();

final class AppForegroundProvider
    extends
        $FunctionalProvider<
          ValueListenable<bool>,
          ValueListenable<bool>,
          ValueListenable<bool>
        >
    with $Provider<ValueListenable<bool>> {
  AppForegroundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appForegroundProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appForegroundHash();

  @$internal
  @override
  $ProviderElement<ValueListenable<bool>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ValueListenable<bool> create(Ref ref) {
    return appForeground(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ValueListenable<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ValueListenable<bool>>(value),
    );
  }
}

String _$appForegroundHash() => r'40aa474dd81424a7c72bbcfbe6c2f5831088e8ed';
