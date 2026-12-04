import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/data/repositories/storage_tryon_image_repository.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  final url = Uri.parse('https://storage.test/result.png');

  StorageTryonImageRepository repository(
    int status,
    List<int> bytes, {
    String? contentType,
  }) {
    final dio = Dio()
      ..httpClientAdapter = FakeHttpAdapter(
        (_) async => ResponseBody.fromBytes(
          bytes,
          status,
          headers: {
            if (contentType != null) Headers.contentTypeHeader: [contentType],
          },
        ),
      );
    return StorageTryonImageRepository(dio);
  }

  test('returns the bytes with the response content type', () async {
    final image = await repository(200, [
      1,
      2,
      3,
    ], contentType: 'image/png; charset=binary').download(url);

    expect(image.bytes, [1, 2, 3]);
    expect(image.mimeType, 'image/png');
  });

  test('assumes jpeg without a content type', () async {
    final image = await repository(200, [1]).download(url);

    expect(image.mimeType, 'image/jpeg');
  });

  test('assumes jpeg for a content type that is not an image', () async {
    final image = await repository(200, [
      1,
    ], contentType: 'application/octet-stream').download(url);

    expect(image.mimeType, 'image/jpeg');
  });

  test('maps an expired link to a forbidden failure', () async {
    await expectLater(
      repository(403, [1]).download(url),
      throwsA(isA<ForbiddenFailure>()),
    );
  });

  test('treats an empty body as a failure', () async {
    await expectLater(
      repository(200, const []).download(url),
      throwsA(isA<AppFailure>()),
    );
  });
}
