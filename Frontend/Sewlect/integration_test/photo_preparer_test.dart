import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:sewlect/features/profile/data/repositories/photo_preparer.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const preparer = PhotoPreparer();

  Uint8List fixture(int width, int height, {int orientation = 1}) {
    final image = img.Image(width: width, height: height)
      ..clear(img.ColorRgb8(200, 210, 230));
    img.fillRect(
      image,
      x1: 0,
      y1: 0,
      x2: width ~/ 4,
      y2: height ~/ 4,
      color: img.ColorRgb8(10, 42, 128),
    );
    image.exif.imageIfd
      ..orientation = orientation
      ..make = 'Sewlect'
      ..model = 'Fixture';
    image.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(45, 1);
    image.exif.gpsIfd['GPSLongitude'] = img.IfdValueRational(25, 1);
    return img.encodeJpg(image);
  }

  List<String> metadataSegments(Uint8List jpeg) {
    final found = <String>[];
    var offset = 2;
    while (offset + 4 <= jpeg.length && jpeg[offset] == 0xFF) {
      final marker = jpeg[offset + 1];
      if (marker == 0xDA) {
        break;
      }
      final length = jpeg[offset + 2] << 8 | jpeg[offset + 3];
      if (marker >= 0xE1 && marker <= 0xEF) {
        final start = offset + 4;
        final end = (start + 40).clamp(start, offset + 2 + length);
        final preview = String.fromCharCodes(
          jpeg.sublist(start, end).map((b) => b >= 32 && b < 127 ? b : 46),
        );
        found.add('APP${marker - 0xE0} ($length bytes): $preview');
      }
      offset += 2 + length;
    }
    return found;
  }

  bool hasMetadataSegment(Uint8List jpeg) => metadataSegments(jpeg).isNotEmpty;

  img.Image decode(Uint8List jpeg) => img.decodeJpg(jpeg)!;

  test('the fixture carries EXIF and GPS', () {
    final source = fixture(400, 300);

    expect(hasMetadataSegment(source), isTrue);
    expect(decode(source).exif.gpsIfd.isEmpty, isFalse);
  });

  test('the output carries no metadata, only a colour profile', () async {
    final output = await preparer.prepare(fixture(400, 300));

    expect(
      metadataSegments(output).where((s) => !s.contains('ICC_PROFILE')),
      isEmpty,
    );
    expect(decode(output).exif.isEmpty, isTrue);
  });

  test('a large image is downscaled to a 2048 px long edge', () async {
    final output = decode(await preparer.prepare(fixture(3000, 1500)));

    expect(output.width, inInclusiveRange(2040, PhotoPreparer.maxEdge));
    expect(output.height, inInclusiveRange(1016, 1024));
  });

  test('a small image is not upscaled', () async {
    final output = decode(await preparer.prepare(fixture(400, 300)));

    expect((output.width, output.height), (400, 300));
  });

  test('a profile picture is a 512 px square JPEG without metadata', () async {
    final source = await preparer.prepare(fixture(1200, 800));
    final output = await preparer.crop(
      source,
      const Rect.fromLTWH(200, 0, 800, 800),
    );

    expect(output.sublist(0, 2), [0xFF, 0xD8]);
    final decoded = decode(output);
    expect((decoded.width, decoded.height), (512, 512));
    expect(
      metadataSegments(output).where((s) => !s.contains('ICC_PROFILE')),
      isEmpty,
    );
  });

  test('an EXIF rotation is applied to the pixels', () async {
    final output = decode(
      await preparer.prepare(fixture(400, 200, orientation: 6)),
    );

    expect((output.width, output.height), (200, 400));
  });
}
