/// The clock as the HUD shows it, `m:ss,d`. The tenths are cut down, so the
/// clock never shows a time not yet reached.
String clockText(Duration time) {
  final tenths = time.inMilliseconds ~/ 100;
  final seconds = (tenths ~/ 10 % 60).toString().padLeft(2, '0');
  return '${tenths ~/ 600}:$seconds,${tenths % 10}';
}

/// The clock read out as a sentence, in whole seconds so that it changes
/// once a second.
String clockLabel(Duration time) =>
    '${time.inMinutes} phút ${time.inSeconds % 60} giây';
