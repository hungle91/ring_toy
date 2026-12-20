import 'dart:math';
import 'dart:ui';

import 'tokens.dart';

/// A shape painted as clear plastic lit from the top left: its fill, a white
/// sheen from the top left corner, a narrow highlight along the top left edge,
/// a dark edge along the bottom right, then the outline. The paths are worked
/// out once, so painting every frame costs no path operations. The outline is
/// [AppStroke.outline] logical pixels wide however the canvas is scaled.
class Plastic {
  /// With no [light], the shape is flat: only its fill and outline. [light] is
  /// the width of the highlight and of the dark edge, in the units of [path].
  /// With no [shade] there is no dark edge. Give [outline] to leave some edges
  /// of [path] without an outline.
  Plastic(
    Path path, {
    required this.base,
    Color? shade,
    double? light,
    Path? outline,
  }) : _path = path,
       _outlinePath = outline ?? path,
       _highlightPath = light == null
           ? null
           : Path.combine(
               PathOperation.difference,
               path,
               path.shift(Offset(light, light)),
             ),
       _shadePath = light == null || shade == null
           ? null
           : Path.combine(
               PathOperation.difference,
               path,
               path.shift(Offset(-light, -light)),
             ),
       _shade = Paint()..color = shade ?? base {
    final bounds = path.getBounds();
    _sheen.shader = Gradient.linear(bounds.topLeft, bounds.center, [
      AppColors.plasticSheen,
      AppColors.plasticSheen.withValues(alpha: 0),
    ]);
  }

  final Color base;
  final Path _path;
  final Path _outlinePath;
  final Path? _highlightPath;
  final Path? _shadePath;
  final Paint _shade;
  final _fill = Paint();
  final _sheen = Paint();
  final _highlight = Paint()..color = AppColors.plasticHighlight;
  final _outline = Paint()
    ..style = PaintingStyle.stroke
    ..color = AppColors.outline;

  /// Paints the shape, with a fill of [fill] instead of [base] if given.
  void paint(Canvas canvas, {Color? fill}) {
    canvas.drawPath(_path, _fill..color = fill ?? base);
    final highlight = _highlightPath;
    if (highlight != null) {
      canvas
        ..drawPath(_path, _sheen)
        ..drawPath(highlight, _highlight);
    }
    final shade = _shadePath;
    if (shade != null) canvas.drawPath(shade, _shade);
    final matrix = canvas.getTransform();
    final scale = sqrt(matrix[0] * matrix[0] + matrix[1] * matrix[1]);
    canvas.drawPath(
      _outlinePath,
      _outline..strokeWidth = AppStroke.outline / scale,
    );
  }
}
