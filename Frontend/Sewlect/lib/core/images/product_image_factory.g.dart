// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_image_factory.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(productImageFactory)
final productImageFactoryProvider = ProductImageFactoryProvider._();

final class ProductImageFactoryProvider
    extends
        $FunctionalProvider<
          ProductImageFactory,
          ProductImageFactory,
          ProductImageFactory
        >
    with $Provider<ProductImageFactory> {
  ProductImageFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productImageFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productImageFactoryHash();

  @$internal
  @override
  $ProviderElement<ProductImageFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProductImageFactory create(Ref ref) {
    return productImageFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProductImageFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProductImageFactory>(value),
    );
  }
}

String _$productImageFactoryHash() =>
    r'ae55e1f4630650ab3bbd31649c04102045be960d';
