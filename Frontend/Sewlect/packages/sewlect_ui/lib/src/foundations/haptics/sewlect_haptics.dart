import 'package:flutter/services.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';

abstract final class SewlectHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> lightImpact() => HapticFeedback.lightImpact();

  static Future<void> mediumImpact() => HapticFeedback.mediumImpact();

  /// A heavier single pulse for errors.
  static Future<void> error() => HapticFeedback.heavyImpact();

  static Future<void> play(SewlectHapticFeedback feedback) =>
      switch (feedback) {
        SewlectHapticFeedback.none => Future<void>.value(),
        SewlectHapticFeedback.selection => selection(),
        SewlectHapticFeedback.lightImpact => lightImpact(),
        SewlectHapticFeedback.mediumImpact => mediumImpact(),
        SewlectHapticFeedback.error => error(),
      };

  /// Plays the haptic the map gives for [action].
  static Future<void> action(SewlectHapticAction action) =>
      play(action.feedback);
}
