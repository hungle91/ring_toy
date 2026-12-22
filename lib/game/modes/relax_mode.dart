import 'package:flutter/foundation.dart' show ValueNotifier;

import '../../ui/tokens.dart';
import 'game_mode.dart';

/// Relax: no clock and no end. Once every ring is counted they rest for a
/// while, fade away and appear again near the tank floor. The round stays
/// played throughout.
class RelaxMode extends GameMode {
  /// How long the rings rest before they fade, in seconds.
  static const restTime = 2.0;
  static final _fadeTime =
      AppMotion.fade.inMicroseconds / Duration.microsecondsPerSecond;

  /// From the step in which the last ring is counted until the rings are
  /// scattered, even if one leaves its peg in between.
  final celebrating = ValueNotifier(false);

  // Since the last celebration began, in the time of the physics steps, so it
  // stands still with the game.
  var _seconds = double.infinity;
  var _wantsShuffle = false;

  @override
  bool get wantsShuffle => _wantsShuffle;

  @override
  double get ringOpacity {
    final faded = (_seconds - restTime) / _fadeTime;
    return (celebrating.value ? 1 - faded : faded - 1).clamp(0.0, 1.0);
  }

  @override
  void update(double step, {required int counted, required int total}) {
    _wantsShuffle = false;
    if (state.value != RoundState.playing) return;
    if (!celebrating.value && counted == total) {
      _seconds = 0;
      celebrating.value = true;
      return;
    }
    _seconds += step;
    if (celebrating.value && _seconds >= restTime + _fadeTime) {
      _wantsShuffle = true;
      celebrating.value = false;
    }
  }

  /// The player had the rings scattered: they show at once, and what was left
  /// of the celebration is dropped.
  void endCelebration() {
    _seconds = double.infinity;
    celebrating.value = false;
  }

  @override
  void restart() {
    super.restart();
    endCelebration();
  }
}
