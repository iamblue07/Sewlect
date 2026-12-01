import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sewlect/core/network/guard_api_call.dart';

final class StorageUploader {
  new(this._dio);

  static const jpegContentType = 'image/jpeg';

  final Dio _dio;

  Future<void> putJpeg(String uploadUrl, Uint8List bytes) => guardApiCall(
    () => _dio.put<void>(
      uploadUrl,
      data: Stream.value(bytes),
      options: Options(
        contentType: jpegContentType,
        headers: {Headers.contentLengthHeader: bytes.length},
      ),
    ),
  );
}
