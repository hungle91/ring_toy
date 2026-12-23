import 'package:material_ui/material_ui.dart';

import '../game/modes/classic_mode.dart';
import '../game/modes/color_mode.dart';
import '../game/modes/game_mode.dart';
import '../game/modes/relax_mode.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';
import '../services/purchases.dart';
import '../services/storage.dart';
import 'clock_text.dart';
import 'components/ad_slot.dart';
import 'components/app_button.dart';
import 'components/app_icon_button.dart';
import 'components/app_page.dart';
import 'components/pressable.dart';
import 'components/shell.dart';
import 'page_route.dart';
import 'paywall_dialog.dart';
import 'tokens.dart';

/// The first page: the name of the game and a card for each mode.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.gameBuilder,
    required this.settingsBuilder,
    this.storage,
    this.purchases,
    this.ads,
  });

  /// Builds the play screen of the mode whose card is tapped.
  final Widget Function(GameMode mode) gameBuilder;
  final WidgetBuilder settingsBuilder;

  /// Holds the best times. Without it the cards show none.
  final Storage? storage;

  /// Sells the full version, which unlocks the Color card. Without it no card
  /// is locked and nothing is for sale.
  final Purchases? purchases;

  /// Gives the banner at the bottom. Without it there is none.
  final Ads? ads;

  static const background = AssetImage('assets/images/home_background.webp');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AdBanner? _banner = widget.ads?.newBanner();

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  // Asks for an ad only if there is none yet.
  void _loadBanner() {
    if (widget.purchases?.fullVersion ?? false) return;
    _banner?.load();
  }

  // So that a play screen opens with its shell already decoded.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(Shell.image, context);
  }

  Future<void> _open(WidgetBuilder page) async {
    await Navigator.push(context, appPageRoute(page));
    if (!mounted) return;
    _loadBanner();
    // The round may have set a new best time.
    setState(() {});
  }

  Future<void> _play(GameMode mode) => _open((_) => widget.gameBuilder(mode));

  Widget _recordedCard(
    String picture,
    String name,
    RecordedMode recorded,
    GameMode Function() newMode, {
    bool locked = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final best = widget.storage?.bestTime(recorded);
    return ModeCard(
      picture: AssetImage(picture),
      name: name,
      detail: locked
          ? l10n.fullVersion
          : best == null
          ? l10n.noBestTime
          : l10n.bestTime(clockText(best, l10n)),
      locked: locked,
      onPressed: locked ? _openFullVersion : () => _play(newMode()),
    );
  }

  void _openFullVersion() => showFullVersionDialog(context, widget.purchases!);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.purchases]),
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locked = widget.purchases?.fullVersion == false;
    return AppPage(
      background: HomeScreen.background,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              child: AppIconButton(
                icon: Icons.settings_rounded,
                onPressed: () => _open(widget.settingsBuilder),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                // Room for the shadows, which the scroll view clips.
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s4,
                  0,
                  AppSpace.s4,
                  AppSpace.s2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.appTitle,
                      style: AppText.title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpace.s6),
                    _recordedCard(
                      'assets/images/mode_classic.webp',
                      l10n.modeClassic,
                      RecordedMode.classic,
                      ClassicMode.new,
                    ),
                    const SizedBox(height: AppSpace.s3),
                    ModeCard(
                      picture: const AssetImage(
                        'assets/images/mode_relax.webp',
                      ),
                      name: l10n.modeRelax,
                      detail: l10n.modeRelaxHint,
                      onPressed: () => _play(RelaxMode()),
                    ),
                    const SizedBox(height: AppSpace.s3),
                    _recordedCard(
                      'assets/images/mode_color.webp',
                      l10n.modeColor,
                      RecordedMode.color,
                      ColorMode.new,
                      locked: locked,
                    ),
                    if (locked) ...[
                      const SizedBox(height: AppSpace.s6),
                      Center(
                        child: AppButton.secondary(
                          label: l10n.unlockFull,
                          onPressed: _openFullVersion,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_banner case final banner?)
            AdSlot(
              banner: banner,
              purchases: widget.purchases,
              padding: const EdgeInsets.only(top: AppSpace.s6),
            ),
        ],
      ),
    );
  }
}

/// The card of a mode.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.picture,
    required this.name,
    required this.detail,
    required this.onPressed,
    this.locked = false,
  });

  final ImageProvider picture;
  final String name;

  /// The line under the name.
  final String detail;
  final VoidCallback onPressed;

  /// Shows a lock in the corner and fades the picture; the text stays as it
  /// is, to keep its contrast.
  final bool locked;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    builder: (context, pressed) => Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: pressed
            ? Color.alphaBlend(AppColors.actionTint, AppColors.surface)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppShadow.sm],
      ),
      child: Stack(
        children: [
          _content(),
          if (locked)
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(
                Icons.lock_rounded,
                size: AppSize.icon,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    ),
  );

  Widget _content() => Row(
    children: [
      Opacity(
        opacity: locked ? AppOpacity.lockedPicture : 1,
        child: SizedBox.square(
          dimension: AppSize.modePicture,
          child: DecoratedBox(
            decoration: BoxDecoration(
              // Seen only until the picture is decoded.
              color: AppColors.waterTop,
              borderRadius: BorderRadius.circular(AppRadius.md),
              image: DecorationImage(image: picture, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
      const SizedBox(width: AppSpace.s4),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: AppText.heading),
            Text(
              detail,
              style: AppText.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    ],
  );
}
