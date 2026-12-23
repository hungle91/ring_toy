import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../game/tilt.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';
import '../services/purchases.dart';
import '../services/settings.dart';
import 'components/app_icon_button.dart';
import 'components/app_page.dart';
import 'components/app_row.dart';
import 'components/app_switch_row.dart';
import 'language_dialog.dart';
import 'paywall_dialog.dart';
import 'tokens.dart';

/// Opens a page in the browser of the phone.
typedef OpenUrl = Future<void> Function(Uri url);

/// The switches and the language of the player, which take effect at once, and
/// the version.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.version,
    this.accelerometer,
    this.purchases,
    this.ads,
    this.openUrl,
  });

  final Settings settings;

  /// Sells and restores the full version. Without it the screen has no row
  /// for either.
  final Purchases? purchases;

  /// Opens the privacy options form. Without it, where the ads SDK does not
  /// ask for the form, or once the player owns the full version, the screen
  /// has no row for it.
  final Ads? ads;

  /// Opens a page of the website in the browser. Without it the two rows of
  /// the legal texts do nothing.
  final OpenUrl? openUrl;

  /// The version of the app, such as 1.0.0.
  final String version;

  /// Listened to until its first reading, to learn whether the phone has the
  /// sensor. Without it, or once it gives an error, the tilt cannot be turned
  /// on.
  final Stream<Xy>? accelerometer;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late var _hasAccelerometer = widget.accelerometer != null;
  StreamSubscription<Xy>? _probe;

  @override
  void initState() {
    super.initState();
    _probe = widget.accelerometer?.listen(
      (_) => _probe?.cancel(),
      onError: (_) {
        _probe?.cancel();
        setState(() => _hasAccelerometer = false);
      },
    );
  }

  @override
  void dispose() {
    _probe?.cancel();
    super.dispose();
  }

  // A page that does not open, as on a phone without a browser, is dropped.
  void _openPage(String name) => widget.openUrl
      ?.call(
        Uri.https('ringtoy.xocami.com', '/$name/', {
          'language': Localizations.localeOf(context).languageCode,
        }),
      )
      .ignore();

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final purchases = widget.purchases;
    final ads = widget.ads;
    final l10n = AppLocalizations.of(context);
    const chevron = Icon(
      Icons.chevron_right_rounded,
      size: AppSize.icon,
      color: AppColors.textSecondary,
    );
    return AppPage(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(child: Text(l10n.settings, style: AppText.title)),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([settings, purchases]),
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(AppSpace.s4),
                children: [
                  AppSwitchRow(
                    label: l10n.sound,
                    value: settings.sound,
                    onChanged: (on) => settings.sound = on,
                  ),
                  AppSwitchRow(
                    label: l10n.haptics,
                    value: settings.haptics,
                    onChanged: (on) => settings.haptics = on,
                  ),
                  AppSwitchRow(
                    label: l10n.tilt,
                    note: l10n.tiltNote,
                    value: settings.tilt && _hasAccelerometer,
                    onChanged: _hasAccelerometer
                        ? (on) => settings.tilt = on
                        : null,
                  ),
                  AppRow(
                    label: l10n.language,
                    trailing: Text(
                      languageName(settings.locale, l10n),
                      style: AppText.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onPressed: () => showLanguageDialog(context, settings),
                  ),
                  if (purchases != null) ...[
                    const SizedBox(height: AppSpace.s6),
                    if (!purchases.fullVersion)
                      AppRow(
                        label: l10n.unlockFull,
                        trailing: chevron,
                        onPressed: () =>
                            showFullVersionDialog(context, purchases),
                      ),
                    AppRow(
                      label: l10n.restorePurchase,
                      trailing: chevron,
                      onPressed: () => showFullVersionDialog(
                        context,
                        purchases,
                        restore: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.s6),
                  if (ads != null &&
                      ads.privacyOptionsRequired &&
                      purchases?.fullVersion != true)
                    AppRow(
                      label: l10n.privacyOptions,
                      trailing: chevron,
                      onPressed: ads.showPrivacyOptions,
                    ),
                  AppRow(
                    label: l10n.privacyPolicy,
                    trailing: chevron,
                    onPressed: () => _openPage('privacy'),
                  ),
                  AppRow(
                    label: l10n.termsOfUse,
                    trailing: chevron,
                    onPressed: () => _openPage('terms'),
                  ),
                  const SizedBox(height: AppSpace.s6),
                  Text(
                    l10n.version(widget.version),
                    style: AppText.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
