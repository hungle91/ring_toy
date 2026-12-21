import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/ui/clock_text.dart';

Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

void main() {
  test(
    'the clock shows minutes, seconds and tenths, cut down to the tenth',
    () {
      expect(clockText(Duration.zero), '0:00,0');
      expect(clockText(ms(42399)), '0:42,3');
      expect(clockText(ms(59999)), '0:59,9');
      expect(clockText(ms(83400)), '1:23,4');
      expect(clockText(ms(600000)), '10:00,0');
      expect(clockText(ms(3903250)), '65:03,2');
    },
  );

  test('the clock is read out in whole minutes and seconds', () {
    expect(clockLabel(Duration.zero), '0 phút 0 giây');
    expect(clockLabel(ms(42999)), '0 phút 42 giây');
    expect(clockLabel(ms(83400)), '1 phút 23 giây');
    expect(clockLabel(ms(3903250)), '65 phút 3 giây');
  });
}
