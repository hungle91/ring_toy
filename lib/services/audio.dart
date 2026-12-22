import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_soloud/flutter_soloud.dart';

/// Plays the sounds of the game. The audio engine starts and loads them
/// in the background: until it has, or if it cannot, the game plays silent.
class Audio {
  Audio() {
    unawaited(_load());
    AppLifecycleListener(
      onShow: () => _keepOutputRunning(true),
      onHide: () {
        _stopSounds();
        _keepOutputRunning(false);
      },
    );
  }

  ({
    AudioSource bup,
    AudioSource tach,
    AudioSource cach,
    AudioSource win,
    AudioSource chime,
  })?
  _sounds;

  Future<void> _load() async {
    try {
      final soloud = SoLoud.instance;
      _keepOutputRunning(true);
      await soloud.init();
      Future<AudioSource> load(String name) =>
          soloud.loadAsset('assets/audio/$name.wav');
      _sounds = (
        bup: await load('bup'),
        tach: await load('tach'),
        cach: await load('cach'),
        win: await load('win'),
        chime: await load('chime'),
      );
    } catch (error) {
      debugPrint('No sound: $error');
    }
  }

  // SoLoud stops the output half a second after the last sound, and starting
  // it again delayed the next bup by about 185 ms on a Xiaomi 13T. So the
  // output keeps running, silent, while the app is on screen.
  void _keepOutputRunning(bool running) {
    try {
      SoLoud.instance.setAudioDeviceIdleTimeout(running ? null : Duration.zero);
    } catch (error) {
      debugPrint('Audio output not changed: $error');
    }
  }

  void _stopSounds() {
    try {
      SoLoud.instance.stopAll();
    } catch (error) {
      debugPrint('Sounds not stopped: $error');
    }
  }

  /// A pump button went down.
  void bup() => _play(_sounds?.bup);

  /// A rim hit a peg or the tank, at a [volume] from 0 to 1.
  void tach(double volume) => _play(_sounds?.tach, volume: volume);

  /// A ring was counted.
  void cach() => _play(_sounds?.cach);

  /// The round was won.
  void win() => _play(_sounds?.win);

  /// Every ring was counted in Relax.
  void chime() => _play(_sounds?.chime);

  void _play(AudioSource? sound, {double volume = 1}) {
    if (sound == null) return;
    try {
      SoLoud.instance.play(sound, volume: volume);
    } catch (error) {
      debugPrint('Sound not played: $error');
    }
  }
}
