import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../game/tilt.dart';
import '../services/settings.dart';
import 'components/app_icon_button.dart';
import 'components/app_page.dart';
import 'components/app_switch_row.dart';
import 'tokens.dart';

/// The switches of the player, which take effect at once, and the version.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.version,
    this.accelerometer,
  });

  final Settings settings;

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

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return AppPage(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Quay lại',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Cài đặt', style: AppText.title),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: settings,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(AppSpace.s4),
                children: [
                  AppSwitchRow(
                    label: 'Âm thanh',
                    value: settings.sound,
                    onChanged: (on) => settings.sound = on,
                  ),
                  AppSwitchRow(
                    label: 'Rung',
                    value: settings.haptics,
                    onChanged: (on) => settings.haptics = on,
                  ),
                  AppSwitchRow(
                    label: 'Nghiêng máy',
                    note: 'Tắt nếu bạn chơi khi nằm hoặc dùng tablet.',
                    value: settings.tilt && _hasAccelerometer,
                    onChanged: _hasAccelerometer
                        ? (on) => settings.tilt = on
                        : null,
                  ),
                  const SizedBox(height: AppSpace.s6),
                  Text(
                    'Phiên bản ${widget.version}',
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
