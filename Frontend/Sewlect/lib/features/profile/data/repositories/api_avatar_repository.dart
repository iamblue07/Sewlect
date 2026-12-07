import 'dart:typed_data';

import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/network/storage_uploader.dart';
import 'package:sewlect/features/profile/data/mappers/avatar_mapper.dart';
import 'package:sewlect/features/profile/domain/models/avatar.dart';
import 'package:sewlect/features/profile/domain/repositories/avatar_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiAvatarRepository implements AvatarRepository {
  new({required this._client, required this._storage});

  final ProfilePictureClient _client;
  final StorageUploader _storage;

  @override
  Future<Avatar> upload(Uint8List jpegBytes) async {
    final target = await guardApiCall(_client.generateUploadUrl1);
    await _storage.putJpeg(target.uploadUrl, jpegBytes);
    final confirmed = await guardApiCall(_client.confirmUpload1);
    return confirmed.toDomain();
  }

  @override
  Future<void> remove() => guardApiCall(_client.delete1);
}
