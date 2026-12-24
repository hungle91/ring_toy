import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The publisher ids at the start of the ad ids: of Xocami, and of Google for
// its test ads.
const _xocami = 'ca-app-pub-6788084596628041';
const _google = 'ca-app-pub-3940256099942544';

// This reads the build configuration: it does not build the app.
void main() {
  // Git on Windows checks the files out with CRLF.
  String read(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');

  // The three rows of the table in docs/admob-ids.md.
  final [app, banner, interstitial] = RegExp('$_xocami[~/]\\d+')
      .allMatches(read('docs/admob-ids.md'))
      .map((match) => match[0]!)
      .toList();

  final manifest = read('android/app/src/main/AndroidManifest.xml');
  final gradle = read('android/app/build.gradle.kts');

  // The block of [gradle] that opens with [name], up to its closing brace.
  String block(String name) =>
      RegExp('$name \\{[^}]*\\}').firstMatch(gradle)![0]!;

  test('only a release build has the real app id in its manifest', () {
    expect(manifest, contains(r'android:value="${admobAppId}"'));
    expect(
      block('defaultConfig'),
      contains('"admobAppId"] = "$_google~3347511713"'),
    );
    expect(block('release'), contains('"admobAppId"] = "$app"'));
  });

  test('only a release build has the real ad units', () {
    for (final (name, real, sample) in [
      ('admob_banner_unit', banner, '$_google/6300978111'),
      ('admob_interstitial_unit', interstitial, '$_google/1033173712'),
    ]) {
      expect(block('defaultConfig'), contains('"$name", "$sample"'));
      expect(block('release'), contains('"$name", "$real"'));
    }
  });

  // Debug builds embed the Dart sources, so an id there would be in them.
  test('the Dart code carries no ad id', () {
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is File && file.path.endsWith('.dart')) {
        expect(file.readAsStringSync(), isNot(contains('ca-app-pub-')));
      }
    }
  });

  test('no other place carries an ad id of Xocami', () {
    final files = [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('android/app/src').listSync(recursive: true),
      ...Directory('android/app').listSync(),
      ...Directory('android').listSync(),
    ].whereType<File>().where((file) => !file.path.endsWith('.png'));
    final ids = [
      for (final file in files)
        ...RegExp('$_xocami[~/]\\d+')
            .allMatches(String.fromCharCodes(file.readAsBytesSync()))
            .map((match) => match[0]),
    ];

    expect(ids, unorderedEquals([app, banner, interstitial]));
  });

  test('the ads SDK measures nothing until the app starts it', () {
    expect(
      manifest,
      contains(
        'android:name="com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT"\n'
        '            android:value="true"',
      ),
    );
  });
}
