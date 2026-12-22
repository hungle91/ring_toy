import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/ui/clock_text.dart';

Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('the clock writes the tenths as the language does', () {
    expect(clockText(ms(42399), en), '0:42.3');
  });

  test(
    'the clock shows minutes, seconds and tenths, cut down to the tenth',
    () {
      expect(clockText(Duration.zero, vi), '0:00,0');
      expect(clockText(ms(42399), vi), '0:42,3');
      expect(clockText(ms(59999), vi), '0:59,9');
      expect(clockText(ms(83400), vi), '1:23,4');
      expect(clockText(ms(600000), vi), '10:00,0');
      expect(clockText(ms(3903250), vi), '65:03,2');
    },
  );
}
