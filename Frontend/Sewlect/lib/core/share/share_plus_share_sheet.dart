import 'package:flutter/services.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/share/share_sheet.dart';
import 'package:share_plus/share_plus.dart';

typedef PlatformShare = Future<ShareResult> Function(ShareParams params);

final class SharePlusShareSheet implements ShareSheet {
  new({PlatformShare? platformShare})
    : _platformShare = platformShare ?? SharePlus.instance.share;

  final PlatformShare _platformShare;

  @override
  Future<void> share({required String text, String? subject}) =>
      _send(ShareParams(text: text, subject: subject));

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String name,
    required String mimeType,
    String? text,
    String? subject,
  }) => _send(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeType)],
      fileNameOverrides: [name],
      text: text,
      subject: subject,
    ),
  );

  Future<void> _send(ShareParams params) async {
    try {
      await _platformShare(params);
    } on PlatformException catch (error) {
      throw AppFailure.unexpected(message: error.message);
    } on MissingPluginException catch (error) {
      throw AppFailure.unexpected(message: error.message);
    }
  }
}
