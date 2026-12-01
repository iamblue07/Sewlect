import 'package:dio/dio.dart';
import 'package:sewlect/core/network/api_timeouts.dart';

abstract final class StorageDioFactory {
  static Dio create() => Dio(
    BaseOptions(
      connectTimeout: ApiTimeouts.connect,
      sendTimeout: ApiTimeouts.storageUpload,
      receiveTimeout: ApiTimeouts.defaultReceive,
    ),
  );
}
