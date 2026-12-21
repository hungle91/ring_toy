import 'package:flutter/foundation.dart' show ValueNotifier;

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
  /// off its peg.
  bool get ignoresPumps => state.value == RoundState.finished;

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
