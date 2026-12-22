import 'package:material_ui/material_ui.dart';

import '../game/modes/classic_mode.dart';
import '../game/modes/color_mode.dart';
import '../game/modes/game_mode.dart';
import '../game/modes/relax_mode.dart';
import '../services/storage.dart';
import 'clock_text.dart';
import 'components/app_icon_button.dart';
import 'components/pressable.dart';
import 'page_route.dart';
import 'tokens.dart';

/// The first page: the name of the game and a card for each mode.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.gameBuilder, this.storage});

  /// Builds the play screen of the mode whose card is tapped.
  final Widget Function(GameMode mode) gameBuilder;

  /// Holds the best times. Without it the cards show none.
  final Storage? storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _play(GameMode mode) async {
    await Navigator.push(
      context,
      appPageRoute(context, (_) => widget.gameBuilder(mode)),
    );
    // The round may have set a new best time.
    if (mounted) setState(() {});
  }

  Widget _recordedCard(
    String name,
    RecordedMode recorded,
    GameMode Function() newMode,
  ) {
    final best = widget.storage?.bestTime(recorded);
    return ModeCard(
      name: name,
      detail: best == null ? 'Chưa có kỷ lục' : 'Kỷ lục ${clockText(best)}',
      detailLabel: best == null ? null : 'Kỷ lục ${clockLabel(best)}',
      onPressed: () => _play(newMode()),
    );
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppText.maxScale,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.contentMaxWidth,
            ),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpace.s4),
                    // Disabled until there is a settings screen (#31).
                    child: AppIconButton(
                      icon: Icons.settings_rounded,
                      label: 'Cài đặt',
                      onPressed: null,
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
                            'Ring Toy',
                            style: AppText.title,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpace.s6),
                          _recordedCard(
                            'Cổ điển',
                            RecordedMode.classic,
                            ClassicMode.new,
                          ),
                          const SizedBox(height: AppSpace.s3),
                          ModeCard(
                            name: 'Thư giãn',
                            detail: 'Chơi không giờ',
                            onPressed: () => _play(RelaxMode()),
                          ),
                          const SizedBox(height: AppSpace.s3),
                          _recordedCard(
                            'Xếp màu',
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
          ),
        ),
      ),
    ),
  );
}

/// The card of a mode, read out as one button.
class ModeCard extends StatelessWidget {
  const ModeCard({
    super.key,
    required this.name,
    required this.detail,
    this.detailLabel,
    required this.onPressed,
  });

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
            // The place of the picture of the mode (#34).
            SizedBox.square(
              dimension: AppSize.modePicture,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.actionTint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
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
