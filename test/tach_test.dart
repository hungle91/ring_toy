import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/tach.dart';

void main() {
  final params = PhysicsParams()
    ..tachMinSpeed = 1
    ..tachFullSpeed = 6
    ..tachMinGap = 0.06;

  test('a hit no faster than tachMinSpeed is silent, one from tachFullSpeed '
      'up is at full volume, and the volume rises in between', () {
    expect(tachVolume(0.5, params), 0);
    expect(tachVolume(1, params), 0);
    expect(tachVolume(3.5, params), closeTo(0.5, 1e-9));
    expect(tachVolume(6, params), 1);
    expect(tachVolume(20, params), 1);
  });

  test('a full speed no higher than the min speed makes every audible hit '
      'full volume', () {
    final flat = PhysicsParams()
      ..tachMinSpeed = 3
      ..tachFullSpeed = 2;

    expect(tachVolume(3, flat), 0);
    expect(tachVolume(3.1, flat), 1);
  });

  const frame = 1 / 60;

  test('a frame with several hits makes one tach, as loud as its fastest '
      'hit', () {
    expect(TachLimiter().next(frame, [2, 5, 3], params), closeTo(0.8, 1e-9));
  });

  test('a frame without an audible hit makes no tach', () {
    final limiter = TachLimiter();

    expect(limiter.next(frame, [], params), isNull);
    expect(limiter.next(frame, [0.8, 1], params), isNull);
  });

  test('a hit less than tachMinGap after the last tach is dropped, and the '
      'gap counts from the last tach played', () {
    final limiter = TachLimiter();
    double? hitAfter(double seconds) => limiter.next(seconds, [6], params);

    expect(hitAfter(frame), 1);
    // 0.05 s after the tach.
    expect(hitAfter(3 * frame), isNull);
    // 0.067 s after it.
    expect(hitAfter(frame), 1);
    expect(hitAfter(frame), isNull);
  });

  test('silent frames count towards the gap', () {
    final limiter = TachLimiter();

    expect(limiter.next(frame, [6], params), 1);
    for (var i = 0; i < 3; i++) {
      expect(limiter.next(frame, [], params), isNull);
    }
    expect(limiter.next(frame, [6], params), 1);
  });
}
