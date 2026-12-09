import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'progress.dart';

enum SoundEffect {
  correct('sounds/correct.wav'),
  wrong('sounds/wrong.wav'),
  complete('sounds/complete.wav'),
  coin('sounds/coin.wav');

  const SoundEffect(this.asset);

  final String asset;
}

/// Plays the short sound effects. Tests swap in their own.
abstract class Sfx {
  Future<void> play(SoundEffect effect);
}

Sfx sfx = AudioSfx();

class AudioSfx implements Sfx {
  AudioPlayer? _player;

  @override
  Future<void> play(SoundEffect effect) async {
    // `flutter test` has no audio engine.
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final player = _player ??= AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop);
      await player.stop();
      await player.play(AssetSource(effect.asset), volume: 1.0);
    } catch (error) {
      debugPrint('Could not play a sound: $error');
    }
  }
}

void effectCorrect(LearnerProgress progress) {
  if (progress.soundOn) sfx.play(SoundEffect.correct);
}

/// A low buzz and a firm tap on the phone, each only if the learner wants it.
void effectWrong(LearnerProgress progress) {
  if (progress.soundOn) sfx.play(SoundEffect.wrong);
  if (progress.vibrationOn) HapticFeedback.heavyImpact();
}

void effectComplete(LearnerProgress progress) {
  if (progress.soundOn) sfx.play(SoundEffect.complete);
}
