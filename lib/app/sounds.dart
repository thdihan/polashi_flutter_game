import 'package:audioplayers/audioplayers.dart';

/// A sound for something the whole table already knows. Nothing here may
/// depend on a player's role or choice, because everyone can hear it.
enum Cue {
  deal,
  flip,
  approved,
  rejected,
  won,
  lost,
  suspense,
  victory,
  defeat
}

/// Plays [Cue]s over whatever the phone is already playing.
class Sounds {
  final _players = <Cue, AudioPlayer>{};

  Future<void> load() async {
    await AudioPlayer.global.setAudioContext(AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
      respectSilence: true,
    ).build());
    for (final cue in Cue.values) {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource('sounds/${cue.name}.wav'));
      _players[cue] = player;
    }
  }

  Future<void> play(Cue cue) async {
    final player = _players[cue];
    await player?.stop();
    await player?.resume();
  }
}
