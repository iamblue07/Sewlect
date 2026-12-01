import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/storage_dio_factory.dart';
import 'package:sewlect/core/network/storage_uploader.dart';

part 'storage_uploader_provider.g.dart';

@Riverpod(keepAlive: true)
StorageUploader storageUploader(Ref ref) {
  final dio = StorageDioFactory.create();
  ref.onDispose(dio.close);
  return StorageUploader(dio);
}
