import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/outfit/data/repositories/outfit_repository_provider.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';

part 'product_detail_provider.g.dart';

@Riverpod(retry: noAutomaticRetry)
Future<ProductDetail> productDetail(Ref ref, String productId) =>
    ref.watch(outfitRepositoryProvider).getProduct(productId);
