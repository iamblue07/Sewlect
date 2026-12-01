import 'dart:typed_data';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/network/storage_uploader.dart';
import 'package:sewlect/features/profile/data/mappers/body_photo_mapper.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/body_photo.dart';
import 'package:sewlect/features/profile/domain/repositories/body_photo_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiBodyPhotoRepository implements BodyPhotoRepository {
  new({required this._client, required this._storage});

  final BodyPhotosClient _client;
  final StorageUploader _storage;

  @override
  Future<BodyPhoto> upload(PhotoType type, Uint8List jpegBytes) async {
    final target = await guardApiCall(
      () => _client.generateUploadUrl(
        body: PresignedUploadRequest(photoType: type.toUploadRequest()),
      ),
    );
    await _storage.putJpeg(target.uploadUrl, jpegBytes);
    final confirmed = await guardApiCall(
      () => _client.confirmUpload(
        body: ConfirmPhotoUploadRequest(photoType: type.toConfirmRequest()),
      ),
    );
    return confirmed.toDomain() ?? (throw const AppFailure.unexpected());
  }

  @override
  Future<List<BodyPhoto>> list() async {
    final photos = await guardApiCall(_client.listPhotos);
    return [for (final photo in photos) ?photo.toDomain()];
  }
}
