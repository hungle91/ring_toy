import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A short phone, two long ones, and two tablets.
const screens = [
  Size(360, 640),
  Size(412, 915),
  Size(360, 840),
  Size(600, 960),
  Size(1024, 1366),
];

void useScreen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// What the [RepaintBoundary] with the key [boundary] draws once [picture] is
/// decoded, at one pixel to a logical pixel.
Future<Drawn> drawn(
  WidgetTester tester,
  GlobalKey boundary,
  ImageProvider picture,
) async {
  final result = await tester.runAsync(() async {
    final context = boundary.currentContext!;
    await precacheImage(picture, context);
    await tester.pump();
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage();
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return Drawn(render.size, rgba!);
  });
  return result!;
}

class Drawn {
  Drawn(this.size, this._rgba);

  final Size size;
  final ByteData _rgba;

  Color at(int x, int y) {
    final i = (y * size.width.toInt() + x) * 4;
    return Color.fromARGB(
      255,
      _rgba.getUint8(i),
      _rgba.getUint8(i + 1),
      _rgba.getUint8(i + 2),
    );
  }

  /// The lowest contrast of [color] with any pixel in [area].
  double contrast(Color color, Rect area) {
    var lowest = double.infinity;
    for (var y = area.top.floor(); y < area.bottom.ceil(); y++) {
      for (var x = area.left.floor(); x < area.right.ceil(); x++) {
        final a = color.computeLuminance();
        final b = at(x, y).computeLuminance();
        lowest = min(lowest, (max(a, b) + 0.05) / (min(a, b) + 0.05));
      }
    }
    return lowest;
  }
}
