import 'package:flutter/foundation.dart' show ValueNotifier;

import 'game_mode.dart';

/// Classic: the clock runs from the first pump until every ring is counted.
class ClassicMode extends GameMode {
  /// The time of the physics steps played, so it stands still with the game.
  final clock = ValueNotifier(Duration.zero);
  var _seconds = 0.0;

  @override
  void update(double step, {required int counted, required int total}) {
    if (state.value != RoundState.playing) return;
    _seconds += step;
    clock.value = Duration(
      microseconds: (_seconds * Duration.microsecondsPerSecond).round(),
    );
    if (counted == total) state.value = RoundState.finished;
  }

  @override
  void restart() {
    super.restart();
    _seconds = 0;
    clock.value = Duration.zero;
  }
}
