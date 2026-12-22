import 'package:material_ui/material_ui.dart';

import '../game/modes/classic_mode.dart';
import '../game/modes/color_mode.dart';
import '../game/modes/game_mode.dart';
import '../game/modes/relax_mode.dart';
import '../l10n/app_localizations.dart';
import '../services/storage.dart';
import 'clock_text.dart';
import 'components/app_icon_button.dart';
import 'components/app_page.dart';
import 'components/pressable.dart';
import 'components/shell.dart';
import 'page_route.dart';
import 'tokens.dart';

/// The first page: the name of the game and a card for each mode.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.gameBuilder,
    required this.settingsBuilder,
    this.storage,
  });

  /// Builds the play screen of the mode whose card is tapped.
  final Widget Function(GameMode mode) gameBuilder;
  final WidgetBuilder settingsBuilder;

  /// Holds the best times. Without it the cards show none.
  final Storage? storage;

  static const background = AssetImage('assets/images/home_background.webp');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // So that a play screen opens with its shell already decoded.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(Shell.image, context);
  }

  Future<void> _play(GameMode mode) async {
    await Navigator.push(
      context,
      appPageRoute(context, (_) => widget.gameBuilder(mode)),
    );
    // The round may have set a new best time.
    if (mounted) setState(() {});
  }

  Widget _recordedCard(
    String picture,
    String name,
    RecordedMode recorded,
    GameMode Function() newMode,
  ) {
    final l10n = AppLocalizations.of(context);
    final best = widget.storage?.bestTime(recorded);
    return ModeCard(
      picture: AssetImage(picture),
      name: name,
      detail: best == null
          ? l10n.noBestTime
          : l10n.bestTime(clockText(best, l10n)),
      detailLabel: best == null ? null : l10n.bestTime(clockLabel(best, l10n)),
      onPressed: () => _play(newMode()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                label: l10n.settings,
                onPressed: () => Navigator.push(
                  context,
                  appPageRoute(context, widget.settingsBuilder),
                ),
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The card of a mode, read out as one button.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.picture,
    required this.name,
    required this.detail,
    this.detailLabel,
    required this.onPressed,
  });

  final ImageProvider picture;
  final String name;

  /// The line under the name, read out as [detailLabel] if given.
  final String detail;
  final String? detailLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Pressable(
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
        child: Row(
          children: [
            SizedBox.square(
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
            const SizedBox(width: AppSpace.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.heading),
                  Text(
                    detail,
                    semanticsLabel: detailLabel,
                    style: AppText.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
