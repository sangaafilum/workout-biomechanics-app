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

///       Google Health Connect (Android)   Apple HealthKit (iOS)
class HealthSyncService {
  static Future<HealthSnapshot> fetchToday() async {
    if (kIsWeb) {
      //   Web              
      return const HealthSnapshot(
        stepsToday: 0,
        activeCaloriesToday: 0,
        sleepHoursLastNight: 7.5,
      );
    }
    //   Android/iOS       `health`      
    return const HealthSnapshot(
      stepsToday: 0,
      activeCaloriesToday: 0,
      sleepHoursLastNight: 7.5,
    );
  }
}
