import 'package:flutter/services.dart';

/// The vibrations of the game, played by MainActivity on Android. Where
/// nothing answers the channel, as on iOS for now, the phone does not vibrate.
class Haptics {
  static const _channel = MethodChannel('com.xocami.ringtoy/haptics');

  /// A pump button went down, or every ring was counted in Relax.
  void light() => _channel.invokeMethod<void>('light').ignore();

  /// A ring was counted.
  void medium() => _channel.invokeMethod<void>('medium').ignore();

  /// The round was won.
  void strong() => _channel.invokeMethod<void>('strong').ignore();
}
