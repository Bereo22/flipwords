import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundManager {
  final AudioPlayer _flipPlayer = AudioPlayer();
  final AudioPlayer _correctPlayer = AudioPlayer();
  final AudioPlayer _wrongPlayer = AudioPlayer();
  
  bool _soundEnabled = true;
  bool get soundEnabled => _soundEnabled;
  
  static const String PREFS_SOUND_ENABLED = "soundEnabled";

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(PREFS_SOUND_ENABLED) ?? true;
    
    _flipPlayer.setReleaseMode(ReleaseMode.stop);
    _correctPlayer.setReleaseMode(ReleaseMode.stop);
    _wrongPlayer.setReleaseMode(ReleaseMode.stop);
  }

  Future<void> playFlipSound() async {
    if (_soundEnabled) {
      await _flipPlayer.stop();
      await _flipPlayer.play(AssetSource('sounds/sound_flip.mp3'));
    }
  }

  Future<void> playCorrectSound() async {
    if (_soundEnabled) {
      await _correctPlayer.stop();
      await _correctPlayer.play(AssetSource('sounds/sound_correct.mp3'));
    }
  }

  Future<void> playWrongSound() async {
    if (_soundEnabled) {
      await _wrongPlayer.stop();
      await _wrongPlayer.play(AssetSource('sounds/sound_wrong.mp3'));
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PREFS_SOUND_ENABLED, enabled);
  }

  void dispose() {
    _flipPlayer.dispose();
    _correctPlayer.dispose();
    _wrongPlayer.dispose();
  }
}
