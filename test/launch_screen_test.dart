import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/ui/tokens.dart';

const _resources = 'android/app/src/main/res';

void main() {
  test('the launch screen has the colour under the home picture', () {
    final colors = File('$_resources/values/colors.xml').readAsStringSync();
    final hex = AppColors.waterTop.toARGB32().toRadixString(16).substring(2);
    expect(
      colors,
      contains('<color name="launch_background">#${hex.toUpperCase()}</color>'),
    );
  });

  test('the dark mode of the system does not change the launch screen', () {
    final night = Directory(_resources)
        .listSync()
        .where((folder) => folder.path.contains('-night'));
    expect(night, isEmpty);
  });
}
