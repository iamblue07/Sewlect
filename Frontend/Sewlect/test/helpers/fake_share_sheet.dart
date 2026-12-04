import 'dart:typed_data';

import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/share/share_sheet.dart';

final class FakeShareSheet implements ShareSheet {
  AppFailure? failure;
  final List<({String text, String? subject})> shared = [];
  final List<
    ({
      Uint8List bytes,
      String name,
      String mimeType,
      String? text,
      String? subject,
    })
  >
  sharedFiles = [];

  @override
  Future<void> share({required String text, String? subject}) async {
    shared.add((text: text, subject: subject));
    _fail();
  }

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String name,
    required String mimeType,
    String? text,
    String? subject,
  }) async {
    sharedFiles.add((
      bytes: bytes,
      name: name,
      mimeType: mimeType,
      text: text,
      subject: subject,
    ));
    _fail();
  }

  void _fail() {
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
  }
}
