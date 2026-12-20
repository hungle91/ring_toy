import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../game/physics_params.dart';

/// The tuning panel, laid over the tank: a button that opens a slider for
/// every tunable of [params] and a switch for every toggle. It exists only in
/// builds made with `--dart-define=TUNING=true`.
class TuningPanel extends StatefulWidget {
  const TuningPanel({super.key, required this.params, required this.onChanged});

  final PhysicsParams params;

  /// Called after a slider or a switch changed [params].
  final VoidCallback onChanged;

  @override
  State<TuningPanel> createState() => _TuningPanelState();
}

class _TuningPanelState extends State<TuningPanel> {
  var _open = false;

  void _change(VoidCallback write) {
    setState(write);
    widget.onChanged();
  }

  Future<void> _copyJson() async {
    final messenger = ScaffoldMessenger.of(context);
    final json = const JsonEncoder.withIndent(
      '  ',
    ).convert(widget.params.tunedValues());
    debugPrint('ring_toy tuning JSON:\n$json');
    await Clipboard.setData(ClipboardData(text: json));
    messenger.showSnackBar(const SnackBar(content: Text('Đã chép')));
  }

  @override
  Widget build(BuildContext context) {
    final params = widget.params;
    return Theme(
      data: ThemeData.dark(),
      // The open panel covers the upper half of the tank, so the rings on the
      // floor and the pump buttons stay in reach while tuning.
      child: FractionallySizedBox(
        alignment: Alignment.topCenter,
        heightFactor: 0.5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilledButton.tonal(
              onPressed: () => setState(() => _open = !_open),
              child: Text(_open ? 'Đóng' : 'Chỉnh'),
            ),
            if (_open)
              Expanded(
                child: Material(
                  color: const Color(0xCC000000),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FilledButton.tonal(
                          onPressed: _copyJson,
                          child: const Text('Chép JSON'),
                        ),
                        for (final toggle in params.toggles)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(toggle.name),
                            value: toggle.read(),
                            onChanged: (value) =>
                                _change(() => toggle.write(value)),
                          ),
                        for (final tunable in params.tunables)
                          Column(
                            key: ValueKey(tunable.name),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${tunable.name}  '
                                '${tunable.read().toStringAsFixed(2)}',
                              ),
                              Slider(
                                min: tunable.min,
                                max: tunable.max,
                                value: tunable.read().clamp(
                                  tunable.min,
                                  tunable.max,
                                ),
                                onChanged: (value) =>
                                    _change(() => tunable.write(value)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
