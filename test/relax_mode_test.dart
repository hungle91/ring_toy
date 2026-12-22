import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/modes/game_mode.dart';
import 'package:ring_toy/game/modes/relax_mode.dart';

const step = 1 / 60;

/// Updates [mode] for [seconds]. Returns how many times it asked for a
/// shuffle.
int play(RelaxMode mode, double seconds, {required int counted}) {
  var shuffles = 0;
  for (var i = 0; i < (seconds / step).round(); i++) {
    mode.update(step, counted: counted, total: 10);
    if (mode.wantsShuffle) shuffles++;
  }
  return shuffles;
}

/// A played round whose last ring has just been counted.
RelaxMode celebrating() {
  final mode = RelaxMode()
    ..pumped()
    ..update(step, counted: 10, total: 10);
  expect(mode.celebrating.value, isTrue);
  return mode;
}

void main() {
  test('fewer rings than all of them celebrate nothing', () {
    final mode = RelaxMode()..pumped();

    expect(play(mode, 10, counted: 9), 0);
    expect(mode.celebrating.value, isFalse);
    expect(mode.ringOpacity, 1);
  });

  test('all rings counted rest for 2 seconds, fade for 0.6, are scattered '
      'once and fade in again, while the round stays played', () {
    final mode = celebrating();

    expect(play(mode, 1.9, counted: 10), 0);
    expect(mode.ringOpacity, 1);

    expect(play(mode, 0.4, counted: 10), 0);
    expect(mode.ringOpacity, closeTo(0.5, 0.05));

    // The game scatters the rings in the step that asks for it.
    var steps = 0;
    while (!mode.wantsShuffle && steps++ < 60) {
      mode.update(step, counted: 10, total: 10);
    }
    expect(steps * step, closeTo(0.3, 0.05));
    expect(mode.ringOpacity, closeTo(0, 0.05));
    expect(mode.celebrating.value, isFalse);

    expect(play(mode, 0.3, counted: 0), 0);
    expect(mode.ringOpacity, closeTo(0.5, 0.05));
    expect(play(mode, 10, counted: 0), 0);
    expect(mode.ringOpacity, 1);
    expect(mode.state.value, RoundState.playing);
    expect(mode.ignoresPumps, isFalse);
    expect(mode.holdsGravityDown, isFalse);
  });

  test('a ring that leaves its peg and comes back during the celebration '
      'neither stops it nor starts another', () {
    final mode = RelaxMode();
    var celebrations = 0;
    mode.celebrating.addListener(() {
      if (mode.celebrating.value) celebrations++;
    });
    mode
      ..pumped()
      ..update(step, counted: 10, total: 10);

    var shuffles = play(mode, 1, counted: 9);
    shuffles += play(mode, 1, counted: 10);
    shuffles += play(mode, 1, counted: 0);

    expect(shuffles, 1);
    expect(celebrations, 1);
  });

  test('all rings can be celebrated again after a shuffle', () {
    final mode = celebrating();
    expect(play(mode, 2.7, counted: 9), 1);

    expect(play(mode, 5, counted: 0), 0);
    expect(play(mode, 2.7, counted: 10), 1);
  });

  test('the celebration stands still while the round is paused', () {
    final mode = celebrating();
    play(mode, 2.3, counted: 10);
    final opacity = mode.ringOpacity;

    mode.pause();
    expect(play(mode, 10, counted: 10), 0);
    expect(mode.ringOpacity, opacity);

    mode.resume();
    expect(play(mode, 0.4, counted: 10), 1);
  });

  test('endCelebration shows the rings at once and leaves the round as it '
      'is', () {
    final mode = celebrating();
    play(mode, 2.3, counted: 10);

    mode.endCelebration();

    expect(mode.ringOpacity, 1);
    expect(play(mode, 5, counted: 0), 0);
    expect(mode.state.value, RoundState.playing);

    final ready = RelaxMode()..endCelebration();
    expect(ready.state.value, RoundState.ready);
  });

  test('restart drops the celebration and readies the round', () {
    final mode = celebrating();
    play(mode, 2.3, counted: 10);

    mode
      ..pause()
      ..restart();

    expect(mode.state.value, RoundState.ready);
    expect(mode.ringOpacity, 1);
    mode.pumped();
    expect(play(mode, 5, counted: 0), 0);
  });
}
