import '../l10n/app_localizations.dart';

/// The clock as the HUD shows it, `m:ss,d` or `m:ss.d` as the language writes
/// it. The tenths are cut down, so the clock never shows a time not yet
/// reached.
String clockText(Duration time, AppLocalizations l10n) {
  final tenths = time.inMilliseconds ~/ 100;
  final seconds = (tenths ~/ 10 % 60).toString().padLeft(2, '0');
  return '${tenths ~/ 600}:$seconds${l10n.decimalSeparator}${tenths % 10}';
}

/// The clock read out as a sentence, in whole seconds so that it changes
/// once a second.
String clockLabel(Duration time, AppLocalizations l10n) =>
    l10n.clockLabel(time.inMinutes, time.inSeconds % 60);
