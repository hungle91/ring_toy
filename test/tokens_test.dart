import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/ui/theme.dart';
import 'package:ring_toy/ui/tokens.dart';

void main() {
  test('the type scale is the table of docs/04-design-system.md', () {
    final scale = {
      AppText.display: (40.0, 44.0, 800),
      AppText.title: (28.0, 34.0, 800),
      AppText.heading: (20.0, 26.0, 700),
      AppText.hud: (20.0, 24.0, 800),
      AppText.body: (16.0, 22.0, 600),
      AppText.label: (14.0, 18.0, 700),
      AppText.caption: (12.0, 16.0, 600),
    };

    for (final MapEntry(key: style, value: (size, line, weight))
        in scale.entries) {
      expect(style.fontFamily, 'Nunito');
      expect(style.fontSize, size);
      expect(style.height! * size, closeTo(line, 1e-9));
      expect(style.fontWeight!.value, weight);
      expect(style.fontVariations, [FontVariation('wght', weight.toDouble())]);
    }
  });

  test('the theme takes its font and colors from the tokens', () {
    final theme = buildTheme();

    expect(theme.textTheme.bodyMedium!.fontFamily, 'Nunito');
    expect(theme.colorScheme.primary, AppColors.action);
    expect(theme.scaffoldBackgroundColor, AppColors.surface);
  });

  testWidgets('Nunito is bundled with the app, not fetched', (tester) async {
    final manifest = await rootBundle.loadString('FontManifest.json');

    expect(manifest, contains('"Nunito"'));
    expect(manifest, contains('assets/fonts/Nunito.ttf'));
    expect(
      (await rootBundle.load('assets/fonts/Nunito.ttf')).lengthInBytes,
      greaterThan(100000),
    );
  });

  // A plain test: the frame that loading a font schedules would fail a
  // widget test.
  test('the digits of the HUD all have the same width, so the running clock '
      'does not shift sideways', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: AppText.hud),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    final zero = width('0');
    for (final digit in '123456789'.split('')) {
      expect(width(digit), zero, reason: digit);
    }
    // The test font gives every character the same width; Nunito does not.
    expect(width(':'), lessThan(zero / 2));
  });
}
