import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/peg_detection.dart';

void main() {
  const foot = (x: 4.0, y: 16.0);
  const top = (x: 4.0, y: 13.0);

  test('a ring lying flat around the peg is on it', () {
    expect(isOnPeg((x: 3.5, y: 15.8), (x: 4.5, y: 15.8), foot, top), isTrue);
  });

  test('a tilted ring whose rims straddle the peg is on it', () {
    expect(isOnPeg((x: 3.6, y: 14.0), (x: 4.4, y: 14.6), foot, top), isTrue);
  });

  test('a ring beside the peg is not on it', () {
    expect(isOnPeg((x: 4.6, y: 15.8), (x: 5.6, y: 15.8), foot, top), isFalse);
  });

  test('a ring above the peg top is not on it', () {
    expect(isOnPeg((x: 3.5, y: 12.5), (x: 4.5, y: 12.5), foot, top), isFalse);
  });

  test('a ring whose rim line touches the peg top is on it', () {
    expect(isOnPeg((x: 3.5, y: 13.0), (x: 4.5, y: 13.0), foot, top), isTrue);
  });

  test('a ring with one rim center right on the peg axis is on it', () {
    expect(isOnPeg((x: 4.0, y: 14.0), (x: 5.0, y: 14.0), foot, top), isTrue);
  });

  test('a ring standing upright along the peg axis above its top is not on '
      'it', () {
    expect(isOnPeg((x: 4.0, y: 12.6), (x: 4.0, y: 11.6), foot, top), isFalse);
  });
}
