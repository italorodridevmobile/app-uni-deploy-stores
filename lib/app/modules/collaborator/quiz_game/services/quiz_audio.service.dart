import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Game sounds (assets/audios). One player for the looping path music and one
/// for short effects; the on/off choice is remembered on the device.
class QuizAudioService extends GetxService {
  static const _prefsKey = 'quiz_game_sound_enabled';

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _effects = AudioPlayer();
  final RxBool enabled = true.obs;
  late final Future<void> _ready = _init();

  Future<void> _init() => _safe(() async {
        final prefs = await SharedPreferences.getInstance();
        enabled.value = prefs.getBool(_prefsKey) ?? true;
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.setVolume(0.25);
      });

  Future<void> toggle() async {
    await _ready;
    enabled.toggle();
    await _safe(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, enabled.value);
    });
    enabled.value ? await playMusic() : await stopMusic();
  }

  Future<void> playMusic() => _safe(() async {
        await _ready;
        if (!enabled.value) return;
        await _music.play(AssetSource('audios/menu_game.aac'));
      });

  Future<void> stopMusic() => _safe(() => _music.stop());

  Future<void> correct() => _effect('audios/acerto_game.aac');

  Future<void> wrong() => _effect('audios/erro_game.aac');

  Future<void> fanfare() => _effect('audios/fase_trombeta_game.aac');

  Future<void> _effect(String asset) => _safe(() async {
        await _ready;
        if (!enabled.value) return;
        await _effects.stop();
        await _effects.play(AssetSource(asset));
      });

  /// Sound must never break the game (missing codec, audio focus, tests).
  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }

  @override
  void onClose() {
    _music.dispose();
    _effects.dispose();
    super.onClose();
  }
}
