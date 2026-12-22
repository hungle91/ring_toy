import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'storage.dart';

/// The settings of the player, read from and written to [Storage].
class Settings extends ChangeNotifier {
  Settings(this._storage)
    : _flags = {for (final s in Setting.values) s: _storage.flag(s)},
      _locale = _localeOf(_storage.languageCode);

  final Storage _storage;
  final Map<Setting, bool> _flags;
  Locale? _locale;

  bool get sound => _flags[Setting.sound]!;
  bool get haptics => _flags[Setting.haptics]!;
  bool get tilt => _flags[Setting.tilt]!;

  set sound(bool value) => _setFlag(Setting.sound, value);
  set haptics(bool value) => _setFlag(Setting.haptics, value);
  set tilt(bool value) => _setFlag(Setting.tilt, value);

  /// `null` follows the language of the phone.
  Locale? get locale => _locale;

  set locale(Locale? value) {
    if (value == _locale) return;
    _locale = value;
    _storage.setLanguageCode(value?.languageCode).ignore();
    notifyListeners();
  }

  void _setFlag(Setting setting, bool value) {
    if (_flags[setting] == value) return;
    _flags[setting] = value;
    _storage.setFlag(setting, value).ignore();
    notifyListeners();
  }

  static Locale? _localeOf(String? code) => code == null ? null : Locale(code);
}
