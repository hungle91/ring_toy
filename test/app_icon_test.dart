import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _resources = 'android/app/src/main/res';

/// Pixels to a dp, by the folder of the density.
const _densities = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

/// A layer of an adaptive icon, and the circle that no launcher cuts into.
const _layerSize = 108;
const _safeRadius = 33;

Future<({int size, Uint8List alpha})> _read(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  expect(image.width, image.height, reason: path);
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  return (
    size: image.width,
    alpha: Uint8List.fromList([
      for (var i = 3; i < rgba.length; i += 4) rgba[i],
    ]),
  );
}

void main() {
  _densities.forEach((folder, scale) {
    test('no launcher cuts into the icon at $folder', () async {
      final layer = await _read(
        '$_resources/mipmap-$folder/ic_launcher_foreground.png',
      );
      expect(layer.size, _layerSize * scale);
      final center = layer.size / 2;
      var reach = 0.0;
      for (var i = 0; i < layer.alpha.length; i++) {
        if (layer.alpha[i] == 0) continue;
        final x = i % layer.size + 0.5 - center;
        final y = i ~/ layer.size + 0.5 - center;
        reach = max(reach, sqrt(x * x + y * y));
      }
      expect(reach, greaterThan(0));
      expect(reach, lessThanOrEqualTo(_safeRadius * scale));
    });

    test('the background fills the icon at $folder', () async {
      final layer = await _read(
        '$_resources/mipmap-$folder/ic_launcher_background.png',
      );
      expect(layer.size, _layerSize * scale);
      expect(layer.alpha.every((alpha) => alpha == 255), isTrue);
    });
  });

  test('the store picture is a full square of 1024', () async {
    final picture = await _read('docs/store/icon_1024.png');
    expect(picture.size, 1024);
    expect(picture.alpha.every((alpha) => alpha == 255), isTrue);
  });
}
