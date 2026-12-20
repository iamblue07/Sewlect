// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'default_models.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The ready-made model photos offered for a catalog.

@ProviderFor(defaultModels)
final defaultModelsProvider = DefaultModelsFamily._();

/// The ready-made model photos offered for a catalog.

final class DefaultModelsProvider
    extends
        $FunctionalProvider<
          List<DefaultModel>,
          List<DefaultModel>,
          List<DefaultModel>
        >
    with $Provider<List<DefaultModel>> {
  /// The ready-made model photos offered for a catalog.
  DefaultModelsProvider._({
    required DefaultModelsFamily super.from,
    required Sex super.argument,
  }) : super(
         retry: null,
         name: r'defaultModelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$defaultModelsHash();

  @override
  String toString() {
    return r'defaultModelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<DefaultModel>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<DefaultModel> create(Ref ref) {
    final argument = this.argument as Sex;
    return defaultModels(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<DefaultModel> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<DefaultModel>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DefaultModelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$defaultModelsHash() => r'4faac928bd909399851cceaa1ae2f81ffe53efbf';

/// The ready-made model photos offered for a catalog.

final class DefaultModelsFamily extends $Family
    with $FunctionalFamilyOverride<List<DefaultModel>, Sex> {
  DefaultModelsFamily._()
    : super(
        retry: null,
        name: r'defaultModelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ready-made model photos offered for a catalog.

  DefaultModelsProvider call(Sex sex) =>
      DefaultModelsProvider._(argument: sex, from: this);

  @override
  String toString() => r'defaultModelsProvider';
}
