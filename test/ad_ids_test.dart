import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The publisher id of Xocami, at the start of its app id and ad unit ids in
// docs/admob-ids.md.
const _xocami = 'ca-app-pub-6788084596628041';

void main() {
  test('no build carries an ad id of Xocami yet', () {
    final files = [
      ...Directory('lib').listSync(recursive: true),
      ...Directory('android/app/src').listSync(recursive: true),
      ...Directory('android/app').listSync(),
      ...Directory('android').listSync(),
    ].whereType<File>();
    expect(files, isNotEmpty);

    final real = files
        .where(
          (file) => latin1.decode(file.readAsBytesSync()).contains(_xocami),
        )
        .map((file) => file.path);

    expect(real, isEmpty);
  });

  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('the manifest has the sample app id of Google', () {
    expect(manifest, contains('ca-app-pub-3940256099942544~3347511713'));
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
