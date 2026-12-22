import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/ui/components/shell.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

// A short phone, two long ones, and two tablets.
const _screens = [
  Size(360, 640),
  Size(412, 915),
  Size(360, 840),
  Size(600, 960),
  Size(1024, 1366),
];

/// The shell alone, as drawn on a screen of [size] at one pixel to a logical
/// pixel.
class _Drawn {
  _Drawn(this.size, this._rgba);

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

void _useScreen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<_Drawn> _drawShell(WidgetTester tester, Size size) async {
  _useScreen(tester, size);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: const ColoredBox(
        color: AppColors.shellEdge,
        child: Shell(child: SizedBox.expand()),
      ),
    ),
  );
  final rgba = await tester.runAsync(() async {
    await precacheImage(Shell.image, key.currentContext!);
    await tester.pump();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes;
  });
  final shell = _Drawn(size, rgba!);
  // The picture, not the flat color under it: lighter at the top left.
  expect(
    shell.at(60, 60).computeLuminance(),
    greaterThan(AppColors.shellBase.computeLuminance() + 0.05),
  );
  return shell;
}

void main() {
  testWidgets('the corners and the rim of the shell are the same on every '
      'screen, up to its edges', (tester) async {
    // The pixels along the diagonal from each corner.
    List<Color> outline(_Drawn shell) {
      final right = shell.size.width.toInt() - 1;
      final bottom = shell.size.height.toInt() - 1;
      return [
        for (var i = 0; i < 40; i++) ...[
          shell.at(i, i),
          shell.at(right - i, i),
          shell.at(i, bottom - i),
          shell.at(right - i, bottom - i),
        ],
      ];
    }

    // The largest difference of a channel, out of 255.
    double apart(Color a, Color b) =>
        255 *
        [(a.r - b.r).abs(), (a.g - b.g).abs(), (a.b - b.b).abs()].reduce(max);

    final first = outline(await _drawShell(tester, _screens.first));
    for (final size in _screens) {
      final shell = await _drawShell(tester, size);
      final here = outline(shell);
      for (var i = 0; i < first.length; i++) {
        expect(apart(here[i], first[i]), lessThan(12), reason: '$size, $i');
      }
      final right = size.width.toInt() - 1;
      final bottom = size.height.toInt() - 1;
      for (final edge in [
        shell.at(0, bottom ~/ 2),
        shell.at(right, bottom ~/ 2),
        shell.at(right ~/ 2, 0),
        shell.at(right ~/ 2, bottom),
      ]) {
        expect(apart(edge, AppColors.shellEdge), greaterThan(12));
      }
    }
  });

  for (final size in _screens) {
    testWidgets('what lies on the shell stands out from it at '
        '${size.width.toInt()} × ${size.height.toInt()}', (tester) async {
      _useScreen(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GameScreen(params: PhysicsParams()),
        ),
      );
      expect(tester.takeException(), isNull);
      final pause = tester.getRect(find.byIcon(Icons.pause_rounded));
      final pumps = [
        for (final label in ['Bơm trái', 'Bơm phải'])
          tester.getRect(find.bySemanticsLabel(label)),
      ];

      final shell = await _drawShell(tester, size);

      expect(
        shell.contrast(AppColors.textPrimary, pause),
        greaterThanOrEqualTo(4.5),
      );
      for (final pump in pumps) {
        expect(
          shell.contrast(AppColors.outline, pump.inflate(AppStroke.outline)),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
