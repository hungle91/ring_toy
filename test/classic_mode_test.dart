import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/modes/classic_mode.dart';
import 'package:ring_toy/game/modes/game_mode.dart';

const step = 1 / 60;

void main() {
  test('the clock stays at zero until the first pump, then runs with the '
      'steps', () {
    final mode = ClassicMode();
    for (var i = 0; i < 60; i++) {
      mode.update(step, counted: 0, total: 10);
    }
    expect(mode.state.value, RoundState.ready);
    expect(mode.clock.value, Duration.zero);

    mode.pumped();
    for (var i = 0; i < 90; i++) {
      mode.update(step, counted: 0, total: 10);
    }

    expect(mode.state.value, RoundState.playing);
    expect(mode.clock.value.inMilliseconds, closeTo(1500, 1));
  });

  test('the round finishes in the step in which the last ring is counted, '
      'and the clock stops there', () {
    final mode = ClassicMode()..pumped();
    for (var counted = 0; counted < 10; counted++) {
      mode.update(step, counted: counted, total: 10);
      expect(mode.state.value, RoundState.playing);
    }

    mode.update(step, counted: 10, total: 10);
    expect(mode.state.value, RoundState.finished);
    final finishTime = mode.clock.value;
    // Ten steps without the last ring, and the one that counted it.
    expect(finishTime.inMicroseconds, closeTo(11 / 60 * 1e6, 1));

    mode.pumped();
    for (var i = 0; i < 60; i++) {
      mode.update(step, counted: i.isEven ? 9 : 10, total: 10);
    }
    expect(mode.state.value, RoundState.finished);
    expect(mode.clock.value, finishTime);
  });

  test('restart readies the round, with the clock at zero until the next '
      'first pump', () {
    final mode = ClassicMode()..pumped();
    mode.update(step, counted: 10, total: 10);

    mode.restart();
    expect(mode.state.value, RoundState.ready);
    expect(mode.clock.value, Duration.zero);

    mode
      ..pumped()
      ..update(step, counted: 0, total: 10);
    expect(mode.state.value, RoundState.playing);
    expect(mode.clock.value.inMicroseconds, closeTo(1 / 60 * 1e6, 1));
  });
}
