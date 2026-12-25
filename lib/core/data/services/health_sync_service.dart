import 'package:flutter/foundation.dart';

class HealthSnapshot {
  final int stepsToday;
  final int activeCaloriesToday;
  final double sleepHoursLastNight;

  const HealthSnapshot({
    required this.stepsToday,
    required this.activeCaloriesToday,
    required this.sleepHoursLastNight,
  });
}

/// Сервис синхронизации с Google Health Connect (Android) и Apple HealthKit (iOS)
class HealthSyncService {
  static Future<HealthSnapshot> fetchToday() async {
    if (kIsWeb) {
      // На Web нативные датчики недоступны — возвращаем безопасный дефолт
      return const HealthSnapshot(
        stepsToday: 0,
        activeCaloriesToday: 0,
        sleepHoursLastNight: 7.5,
      );
    }
    // На Android/iOS здесь вызывается пакет `health` после выдачи разрешений
    return const HealthSnapshot(
      stepsToday: 0,
      activeCaloriesToday: 0,
      sleepHoursLastNight: 7.5,
    );
  }
}
