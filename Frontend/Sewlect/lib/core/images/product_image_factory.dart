import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_image_factory.g.dart';

typedef ProductImageFactory = ImageProvider Function(Uri url, String productId);

@Riverpod(keepAlive: true)
ProductImageFactory productImageFactory(Ref ref) =>
    (url, productId) =>
        CachedNetworkImageProvider(url.toString(), cacheKey: productId);
