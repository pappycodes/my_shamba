import 'package:flutter_tts/flutter_tts.dart';

class AudioGuideService {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;
  String _currentLanguage = 'sw-KE'; // Default to Swahili for East African farmers

  AudioGuideService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage(_currentLanguage);
      await _tts.setSpeechRate(0.45); // Calm, clear pace for easy listening
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() => _isSpeaking = true);
      _tts.setCompletionHandler(() => _isSpeaking = false);
      _tts.setErrorHandler((_) => _isSpeaking = false);
    } catch (_) {}
  }

  bool get isSpeaking => _isSpeaking;
  String get currentLanguage => _currentLanguage;

  Future<void> setLanguage(String langCode) async {
    _currentLanguage = langCode;
    await _tts.setLanguage(langCode);
  }

  Future<void> speak(String textInSwahili, String textInEnglish) async {
    try {
      if (_isSpeaking) {
        await _tts.stop();
        _isSpeaking = false;
        return;
      }

      final textToSpeak = _currentLanguage.startsWith('sw') ? textInSwahili : textInEnglish;
      await _tts.speak(textToSpeak);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
      _isSpeaking = false;
    } catch (_) {}
  }
}
