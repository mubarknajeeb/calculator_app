import 'package:flutter/services.dart';

class FeedbackHelper {
  const FeedbackHelper._();

  static void tap({required bool hapticsEnabled, required bool soundEnabled}) {
    if (hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    if (soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static void select({required bool hapticsEnabled, required bool soundEnabled}) {
    if (hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    if (soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static void medium({required bool hapticsEnabled, required bool soundEnabled}) {
    if (hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }
}
