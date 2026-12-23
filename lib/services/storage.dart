import 'package:shared_preferences/shared_preferences.dart';

/// The modes that keep a best time. Relax has none.
enum RecordedMode { classic, color }

/// The on/off settings. Each is on until the player turns it off.
enum Setting { sound, haptics, tilt }

/// What the app keeps on the phone, as in the “Dữ liệu lưu trên máy” table of
/// docs/03-system-design.md. A value that is missing, of the wrong type or out
/// of range reads as its default, and a failed write is dropped: the game never
/// stops for stored data.
class Storage {
  Storage._(this._prefs);

  /// The languages the app has strings for.
  static const languageCodes = {'vi', 'en'};

  static const _localeKey = 'settings_locale';
  static const _fullVersionKey = 'entitlement_full';
  static const _roundsCompletedKey = 'rounds_completed';
  static const _roundsAtLastAdKey = 'rounds_at_last_ad';

  static String _bestTimeKey(RecordedMode mode) => 'best_time_${mode.name}_ms';
  static String _settingKey(Setting setting) => 'settings_${setting.name}';

  static Future<Storage> load() async => Storage._(
    await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(
        allowList: {
          for (final mode in RecordedMode.values) _bestTimeKey(mode),
          for (final setting in Setting.values) _settingKey(setting),
          _localeKey,
          _fullVersionKey,
          _roundsCompletedKey,
          _roundsAtLastAdKey,
        },
      ),
    ),
  );

  final SharedPreferencesWithCache _prefs;

  Duration? bestTime(RecordedMode mode) {
    final ms = _read(() => _prefs.getInt(_bestTimeKey(mode)));
    return ms == null || ms <= 0 ? null : Duration(milliseconds: ms);
  }

  /// Keeps [time] if there is no best time yet or it is shorter. Returns
  /// whether it was kept, which is a new record, without waiting for the write.
  bool submitTime(RecordedMode mode, Duration time) {
    final best = bestTime(mode);
    if (best != null && time >= best) return false;
    _write(_prefs.setInt(_bestTimeKey(mode), time.inMilliseconds)).ignore();
    return true;
  }

  bool flag(Setting setting) =>
      _read(() => _prefs.getBool(_settingKey(setting))) ?? true;

  Future<void> setFlag(Setting setting, bool value) =>
      _write(_prefs.setBool(_settingKey(setting), value));

  /// `null` follows the language of the phone.
  String? get languageCode {
    final code = _read(() => _prefs.getString(_localeKey));
    return languageCodes.contains(code) ? code : null;
  }

  Future<void> setLanguageCode(String? code) =>
      _write(_prefs.setString(_localeKey, code ?? ''));

  /// Whether the full version is owned, as the store last said.
  bool get fullVersion => _read(() => _prefs.getBool(_fullVersionKey)) ?? false;

  Future<void> setFullVersion(bool owned) =>
      _write(_prefs.setBool(_fullVersionKey, owned));

  /// The Classic rounds that the player has won without the full version.
  int get roundsCompleted => _count(_roundsCompletedKey);

  Future<void> setRoundsCompleted(int rounds) =>
      _write(_prefs.setInt(_roundsCompletedKey, rounds));

  /// What [roundsCompleted] was as the last full-screen ad was shown.
  int get roundsAtLastAd => _count(_roundsAtLastAdKey);

  Future<void> setRoundsAtLastAd(int rounds) =>
      _write(_prefs.setInt(_roundsAtLastAdKey, rounds));

  int _count(String key) {
    final count = _read(() => _prefs.getInt(key)) ?? 0;
    return count < 0 ? 0 : count;
  }

  T? _read<T>(T? Function() read) {
    try {
      return read();
    } on Object {
      return null;
    }
  }

  Future<void> _write(Future<void> write) async {
    try {
      await write;
    } on Object {
      // The value stays in the cache for this run.
    }
  }
}
