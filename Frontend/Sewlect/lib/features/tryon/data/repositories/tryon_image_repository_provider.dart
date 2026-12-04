import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/storage_dio_factory.dart';
import 'package:sewlect/features/tryon/data/repositories/storage_tryon_image_repository.dart';
import 'package:sewlect/features/tryon/domain/repositories/tryon_image_repository.dart';

part 'tryon_image_repository_provider.g.dart';

@Riverpod(keepAlive: true)
TryonImageRepository tryonImageRepository(Ref ref) {
  final dio = StorageDioFactory.create();
  ref.onDispose(dio.close);
  return StorageTryonImageRepository(dio);
}
