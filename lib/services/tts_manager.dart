import 'package:flutter_tts/flutter_tts.dart';

class TtsManager {
  final FlutterTts _flutterTts = FlutterTts();

  final Map<String, String> languageCodes = {
    'en': 'en-US',
    'tr': 'tr-TR',
    'es': 'es-ES',
    'de': 'de-DE',
    'fr': 'fr-FR',
  };

  Future<void> init() async {
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> speak(String text, String langCode) async {
    try {
      await _flutterTts.stop();
      final ttsLangCode = languageCodes[langCode] ?? 'en-US';
      await _flutterTts.setLanguage(ttsLangCode);
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS error: $e');
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  void dispose() {
    _flutterTts.stop();
  }
}
