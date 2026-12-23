import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The publisher ids at the start of the ad ids: of Xocami, and of Google for
// its test ads.
const _xocami = 'ca-app-pub-6788084596628041';
const _google = 'ca-app-pub-3940256099942544';

// This reads the sources: a test never runs in release mode, so it cannot see
// what a release build picks.
void main() {
  String read(String path) => File(path).readAsStringSync();

  // The three rows of the table in docs/admob-ids.md.
  final [app, banner, interstitial] = RegExp('$_xocami[~/]\\d+')
      .allMatches(read('docs/admob-ids.md'))
      .map((match) => match[0]!)
      .toList();

  final manifest = read('android/app/src/main/AndroidManifest.xml');
  final gradle = read('android/app/build.gradle.kts');
  final ads = read('lib/services/ads.dart');

  test('only a release build has the real app id in its manifest', () {
    expect(manifest, contains(r'android:value="${admobAppId}"'));
    expect(
      gradle,
      matches('defaultConfig \\{[^}]*"admobAppId"\\] = "$_google~3347511713"'),
    );
    expect(gradle, matches('release \\{[^}]*"admobAppId"\\] = "$app"'));
  });

  test('only a release build asks for the real ad units', () {
    for (final (real, sample) in [
      (banner, '$_google/6300978111'),
      (interstitial, '$_google/1033173712'),
    ]) {
      expect(ads, matches("kReleaseMode\\s*\\?\\s*'$real'\\s*:\\s*'$sample'"));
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
