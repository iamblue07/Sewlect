import 'dart:convert';

import 'package:sewlect_api/sewlect_api.dart';

abstract final class ErrorBodyParser {
  static ErrorResponse? parse(Object? body) {
    try {
      final json = body is String ? jsonDecode(body) : body;
      return json is Map<String, Object?> && _isWellTyped(json)
          ? ErrorResponse.fromJson(json)
          : null;
    } on Exception {
      return null;
    }
  }

  static bool _isWellTyped(Map<String, Object?> json) =>
      json['timestamp'] is String? &&
      json['status'] is int? &&
      json['error'] is String? &&
      json['message'] is String? &&
      json['path'] is String? &&
      json['correlationId'] is String? &&
      json['code'] is String? &&
      switch (json['fieldErrors']) {
        null => true,
        final Map<String, Object?> fieldErrors => fieldErrors.values.every(
          (message) => message is String,
        ),
        _ => false,
      };
}
