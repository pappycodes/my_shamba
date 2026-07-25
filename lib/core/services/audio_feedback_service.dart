import 'package:flutter/services.dart';
import 'audio_guide_service.dart';
import '../../injection_container.dart';

class AudioFeedbackService {
  static Future<void> playAddLogCue(String label) async {
    try {
      await HapticFeedback.mediumImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> playSuccessSaveCue(String itemTitle) async {
    try {
      await HapticFeedback.heavyImpact();
      await SystemSound.play(SystemSoundType.click);
      // Optional brief audio speak
      try {
        final tts = sl<AudioGuideService>();
        await tts.speak('$itemTitle imehifadhiwa!', '$itemTitle saved successfully!');
      } catch (_) {}
    } catch (_) {}
  }

  static Future<void> playRemoveCue() async {
    try {
      await HapticFeedback.lightImpact();
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }
}
