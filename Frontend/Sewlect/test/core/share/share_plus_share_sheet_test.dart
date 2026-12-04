import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/share/share_plus_share_sheet.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  test('hands the text and subject to the platform', () async {
    ShareParams? params;
    final sheet = SharePlusShareSheet(
      platformShare: (value) async {
        params = value;
        return const ShareResult('', ShareResultStatus.success);
      },
    );

    await sheet.share(text: 'Hello', subject: 'Subject');

    expect(params?.text, 'Hello');
    expect(params?.subject, 'Subject');
  });

  test('hands a file with its name and text to the platform', () async {
    ShareParams? params;
    final sheet = SharePlusShareSheet(
      platformShare: (value) async {
        params = value;
        return const ShareResult('', ShareResultStatus.success);
      },
    );

    await sheet.shareFile(
      bytes: Uint8List.fromList([1, 2, 3]),
      name: 'look.png',
      mimeType: 'image/png',
      text: 'Hello',
      subject: 'Subject',
    );

    expect(params?.files, hasLength(1));
    expect(params?.files?.single.mimeType, 'image/png');
    expect(params?.fileNameOverrides, ['look.png']);
    expect(params?.text, 'Hello');
    expect(params?.subject, 'Subject');
  });

  test('a dismissed sheet is not an error', () async {
    final sheet = SharePlusShareSheet(
      platformShare: (_) async =>
          const ShareResult('', ShareResultStatus.dismissed),
    );

    await expectLater(sheet.share(text: 'Hello'), completes);
  });

  test('a platform failure becomes an AppFailure', () async {
    final sheet = SharePlusShareSheet(
      platformShare: (_) async => throw PlatformException(code: 'broken'),
    );

    await expectLater(
      sheet.share(text: 'Hello'),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
