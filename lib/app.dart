import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/modes/classic_mode.dart';
import 'game/modes/color_mode.dart';
import 'game/physics_params.dart';
import 'game/tilt.dart';
import 'l10n/app_localizations.dart';
import 'services/ads.dart';
import 'services/audio.dart';
import 'services/haptics.dart';
import 'services/purchases.dart';
import 'services/screen_awake.dart';
import 'services/settings.dart';
import 'services/storage.dart';
import 'ui/game_screen.dart';
import 'ui/home_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/tuning_panel.dart';

// A compile-time constant, so a build without the flag drops the tuning panel.
const _tuning = bool.fromEnvironment('TUNING');

// Dark icons: white ones stand out neither on the shell nor on the surface
// color.
const _systemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
);

/// Not [AppLocalizations.localizationsDelegates]: the Material strings in that
/// list are for `flutter/material.dart`, so `material_ui` would have none.
const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

class RingToyApp extends StatelessWidget {
  const RingToyApp({
    super.key,
    required this.params,
    required this.settings,
    required this.version,
    this.accelerometer,
    this.audio,
    this.haptics,
    this.screenAwake,
    this.storage,
    this.purchases,
    this.ads,
    this.openUrl,
  });

  final PhysicsParams params;

  /// Read each time a round opens: what is switched off is not given to it.
  final Settings settings;

  /// See [SettingsScreen.version].
  final String version;

  /// See [GameScreen.accelerometer].
  final Stream<Xy>? accelerometer;

  /// See [GameScreen.audio].
  final Audio? audio;
  final Haptics? haptics;

  /// See [GameScreen.screenAwake].
  final ScreenAwake? screenAwake;

  /// Holds the best times. Absent in tests that need none.
  final Storage? storage;

  /// See [HomeScreen.purchases].
  final Purchases? purchases;

  /// See [HomeScreen.ads] and [SettingsScreen.ads]. Given to a round only in
  /// Classic and without the full version: see [GameScreen.ads].
  final Ads? ads;

  /// See [SettingsScreen.openUrl].
  final OpenUrl? openUrl;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: settings.locale,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _systemBars,
        child: MediaQuery.withNoTextScaling(child: child!),
      ),
      home: HomeScreen(
        storage: storage,
        purchases: purchases,
        ads: ads,
        gameBuilder: (mode) => GameScreen(
          params: params,
          mode: mode,
          accelerometer: settings.tilt ? accelerometer : null,
          audio: settings.sound ? audio : null,
          haptics: settings.haptics ? haptics : null,
          screenAwake: screenAwake,
          storage: storage,
          purchases: purchases,
          ads:
              mode is ClassicMode &&
                  mode is! ColorMode &&
                  !(purchases?.fullVersion ?? false)
              ? ads
              : null,
          tankOverlayBuilder: _tuning
              ? (onParamsChanged) =>
                    TuningPanel(params: params, onChanged: onParamsChanged)
              : null,
          showForceZones: _tuning,
        ),
        settingsBuilder: (_) => SettingsScreen(
          settings: settings,
          purchases: purchases,
          ads: ads,
          openUrl: openUrl,
          accelerometer: accelerometer,
          version: version,
        ),
      ),
    ),
  );
}
