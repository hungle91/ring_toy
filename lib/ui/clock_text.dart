import '../l10n/app_localizations.dart';

/// The clock as the HUD shows it, `m:ss,d` or `m:ss.d` as the language writes
/// it. The tenths are cut down, so the clock never shows a time not yet
/// reached.
String clockText(Duration time, AppLocalizations l10n) {
  final tenths = time.inMilliseconds ~/ 100;
  final seconds = (tenths ~/ 10 % 60).toString().padLeft(2, '0');
  return '${tenths ~/ 600}:$seconds${l10n.decimalSeparator}${tenths % 10}';
}
