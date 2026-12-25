import 'package:flutter/material.dart';

/// Сервис умных напоминаний (Pre-workout, Вода, Вечерний белок)
class NotificationService {
  static void showPreWorkoutCarbReminder(BuildContext context) {
    _showBanner(context, '⚡ 1.5h to workout: Time to close your pre-workout carb window!');
  }

  static void showHydrationReminder(BuildContext context) {
    _showBanner(context, '💧 Hydration check: Take 2–3 sips of water (~100 ml).');
  }

  static void showEveningProteinReminder(BuildContext context, int remainingProteinG) {
    if (remainingProteinG > 30) {
      _showBanner(context, '🥩 $remainingProteinG g protein left today — don\'t forget your evening protein!');
    }
  }

  static void _showBanner(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A1F2E),
      ),
    );
  }
}
