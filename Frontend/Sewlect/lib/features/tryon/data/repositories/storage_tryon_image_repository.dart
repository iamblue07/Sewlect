import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_image.dart';
import 'package:sewlect/features/tryon/domain/repositories/tryon_image_repository.dart';

final class StorageTryonImageRepository implements TryonImageRepository {
  new(this._dio);

  static const _fallbackMimeType = 'image/jpeg';

  final Dio _dio;

  @override
  Future<TryonImage> download(Uri url) async {
    final response = await guardApiCall(
      () => _dio.getUri<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      ),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const AppFailure.unexpected();
    }
    final contentType = response.headers.value(Headers.contentTypeHeader);
    final mimeType = contentType?.split(';').first.trim().toLowerCase() ?? '';
    return TryonImage(
      bytes: Uint8List.fromList(bytes),
      mimeType: mimeType.startsWith('image/') ? mimeType : _fallbackMimeType,
    );
  }
}
