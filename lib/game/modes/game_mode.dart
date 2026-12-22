import 'package:flutter/foundation.dart' show ValueNotifier;

import '../ring_group.dart';

/// The states of a round, as in the “Trạng thái ván” table of
/// docs/02-game-spec.md.
enum RoundState { ready, playing, paused, finished }

/// The rules that every mode shares. A mode is told what the game counts and
/// decides the state of the round; it touches the physics only through what
/// the game reads from it.
abstract class GameMode {
  final state = ValueNotifier(RoundState.ready);

  /// The tilt of the phone sets the gravity only while the round is played,
  /// so that every round starts from the same place.
  bool get holdsGravityDown =>
      state.value == RoundState.ready || state.value == RoundState.finished;

  /// Once the round is won the jets no longer push, so that no ring is blown
  /// off its peg. A paused round takes no pump either.
  bool get ignoresPumps => state.value == RoundState.finished || isPaused;

  /// The game stands still, the bubbles and the pulses included.
  bool get isPaused => state.value == RoundState.paused;

  /// The only group whose rings count on each peg, from left to right. Without
  /// it every ring counts on every peg.
  List<RingGroup>? get pegGroups => null;

  /// Read after every [update]: whether the game is to scatter the rings now.
  bool get wantsShuffle => false;

  /// How opaque the rings are drawn, from 0 to 1.
  double get ringOpacity => 1;

  var _beforePause = RoundState.ready;

  /// The round stands still, from whatever state it is in, until [resume].
  void pause() {
    if (isPaused) return;
    _beforePause = state.value;
    state.value = RoundState.paused;
  }

  /// The round goes back to the state it was paused in.
  void resume() {
    if (isPaused) state.value = _beforePause;
  }

  /// A pump button went down: the first one starts the round.
  void pumped() {
    if (state.value == RoundState.ready) state.value = RoundState.playing;
  }

  /// Called after every physics step of [step] seconds, with how many of the
  /// [total] rings are counted after it.
  void update(double step, {required int counted, required int total});

  /// The round starts again. The game scatters the rings.
  void restart() => state.value = RoundState.ready;
}
