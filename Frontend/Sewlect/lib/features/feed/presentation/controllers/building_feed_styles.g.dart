// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'building_feed_styles.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(buildingFeedStyles)
final buildingFeedStylesProvider = BuildingFeedStylesProvider._();

final class BuildingFeedStylesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  BuildingFeedStylesProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'buildingFeedStylesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$buildingFeedStylesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return buildingFeedStyles(ref);
  }
}

String _$buildingFeedStylesHash() =>
    r'72e36d15b0d51adb533725f008d78fbc9f564ae6';
