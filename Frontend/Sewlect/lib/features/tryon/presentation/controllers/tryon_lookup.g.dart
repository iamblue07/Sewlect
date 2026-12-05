// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tryon_lookup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tryonLookup)
final tryonLookupProvider = TryonLookupFamily._();

final class TryonLookupProvider
    extends
        $FunctionalProvider<
          AsyncValue<TryonSummary?>,
          TryonSummary?,
          FutureOr<TryonSummary?>
        >
    with $FutureModifier<TryonSummary?>, $FutureProvider<TryonSummary?> {
  TryonLookupProvider._({
    required TryonLookupFamily super.from,
    required String super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'tryonLookupProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tryonLookupHash();

  @override
  String toString() {
    return r'tryonLookupProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TryonSummary?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TryonSummary?> create(Ref ref) {
    final argument = this.argument as String;
    return tryonLookup(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TryonLookupProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tryonLookupHash() => r'74f4e806db4f8e406a1c6a87533a2d7f3ba575fd';

final class TryonLookupFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TryonSummary?>, String> {
  TryonLookupFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'tryonLookupProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TryonLookupProvider call(String id) =>
      TryonLookupProvider._(argument: id, from: this);

  @override
  String toString() => r'tryonLookupProvider';
}
