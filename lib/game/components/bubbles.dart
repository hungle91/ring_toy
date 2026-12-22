import 'dart:math';

import 'dart:ui';

import 'package:flame/components.dart';

import '../../ui/tokens.dart';
import '../physics_params.dart';

// Decoration only, so these numbers stay out of PhysicsParams. Tank units,
// tank units per second and seconds.
const _bubblesPerBurst = 8;
// The oldest bubbles go first, so pumping fast cannot pile them up.
const _maxBubbles = 100;
const _slowestRise = 4.0;
const _fastestRise = 8.0;
const _shortestLife = 1.0;
const _longestLife = 1.5;
const _endScale = 0.4;

class _Bubble {
  _Bubble(this.position, this.rise, this.life, this.startDiameter);

  final Vector2 position;
  final double rise;
  final double life;

  // Logical pixels.
  final double startDiameter;
  double age = 0;
}

/// The bubbles that a pulse sends up from a jet. They are drawn only: no
/// physics body, so they touch nothing. They shrink and fade as they rise.
class Bubbles extends Component with HasGameReference {
  Bubbles(this.params) : super(priority: 4);

  final PhysicsParams params;
  // Its own random source, so that drawing bubbles leaves the pulse strengths
  // of a seeded game unchanged.
  final _random = Random();
  final _bubbles = <_Bubble>[];
  final _fill = Paint();
  final _outline = Paint()..style = PaintingStyle.stroke;

  /// Where each bubble is now, in tank coordinates.
  List<Vector2> get positions => [
    for (final bubble in _bubbles) bubble.position.clone(),
  ];

  /// Sends a burst of bubbles, as wide as the mouth of a jet, up from the
  /// tank floor at [x].
  void burst(double x) {
    for (var i = 0; i < _bubblesPerBurst; i++) {
      _bubbles.add(
        _Bubble(
          Vector2(
            x + (_random.nextDouble() - 0.5) * params.forceZoneMouthWidth,
            params.tankHeight,
          ),
          _between(_slowestRise, _fastestRise),
          _between(_shortestLife, _longestLife),
          _between(AppBubble.smallest, AppBubble.largest),
        ),
      );
    }
    if (_bubbles.length > _maxBubbles) {
      _bubbles.removeRange(0, _bubbles.length - _maxBubbles);
    }
  }

  void clear() => _bubbles.clear();

  double _between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  @override
  void update(double dt) {
    for (final bubble in _bubbles) {
      bubble.age += dt;
      bubble.position.y -= bubble.rise * dt;
    }
    _bubbles.removeWhere(
      (bubble) => bubble.age >= bubble.life || bubble.position.y < 0,
    );
  }

  @override
  void render(Canvas canvas) {
    // The scale the tank is drawn at. The zoom of a Forge2D viewfinder leaves
    // out its metersToPixels.
    final unitsPerPixel = 1 / game.camera.viewfinder.transform.scale.x;
    _outline.strokeWidth = AppStroke.bubble * unitsPerPixel;
    for (final bubble in _bubbles) {
      final progress = bubble.age / bubble.life;
      final remaining = 1 - progress;
      final radius =
          bubble.startDiameter /
          2 *
          (1 - (1 - _endScale) * progress) *
          unitsPerPixel;
      final center = bubble.position.toOffset();
      _fill.color = AppColors.bubble.withValues(
        alpha: AppColors.bubble.a * remaining,
      );
      _outline.color = AppColors.bubbleOutline.withValues(alpha: remaining);
      canvas
        ..drawCircle(center, radius, _fill)
        ..drawCircle(center, radius, _outline);
    }
  }
}
