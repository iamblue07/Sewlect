import 'dart:io';

import 'package:image/image.dart' as img;

const _width = 768;
const _height = 1024;
const _directory = 'assets/onboarding/default_models';

void main() {
  Directory(_directory).createSync(recursive: true);
  for (final prefix in ['women', 'men']) {
    for (var number = 1; number <= 4; number++) {
      final image = _silhouette();
      File('$_directory/${prefix}_$number.jpg')
          .writeAsBytesSync(img.encodeJpg(image, quality: 85));
    }
  }
}

img.Image _silhouette() {
  final background = img.ColorRgb8(0xEE, 0xF4, 0xFF);
  final figure = img.ColorRgb8(0xC9, 0xDB, 0xFF);
  final image = img.Image(width: _width, height: _height)..clear(background);
  const centerX = _width ~/ 2;
  img.fillCircle(image, x: centerX, y: 170, radius: 80, color: figure);
  img.fillRect(
    image,
    x1: centerX - 150,
    y1: 270,
    x2: centerX + 150,
    y2: 620,
    radius: 60,
    color: figure,
  );
  img.fillRect(
    image,
    x1: centerX - 120,
    y1: 600,
    x2: centerX - 15,
    y2: 980,
    radius: 30,
    color: figure,
  );
  img.fillRect(
    image,
    x1: centerX + 15,
    y1: 600,
    x2: centerX + 120,
    y2: 980,
    radius: 30,
    color: figure,
  );
  return image;
}
