import '../entities/user.dart';
import '../value_objects/index.dart';
import 'hypertrophy_volume_tables.dart';
import 'hypertrophy_volume_advanced.dart';

/// Прогнозирование гипертрофии и утилиты
class HypertrophyPrediction {
  /// Прогноз гипертрофии за мезоцикл
  static double predictHypertrophy({
    required UserProfile user,
    required Map<MuscleGroup, int> weeklySets,
    required int weeks,
    required double adherence,
  }) {
    double weeklyPotential;
    switch (user.experienceLevel) {
      case ExperienceLevel.beginner:
        weeklyPotential = 0.25;
        break;
      case ExperienceLevel.intermediate:
        weeklyPotential = 0.12;
        break;
      case ExperienceLevel.advanced:
        weeklyPotential = 0.05;
        break;
      case ExperienceLevel.elite:
        weeklyPotential = 0.02;
        break;
    }

    if (user.gender == Gender.female) {
      weeklyPotential *= 0.6;
    }

    final avgSets = weeklySets.values.isEmpty
        ? 10
        : weeklySets.values.reduce((a, b) => a + b) / weeklySets.length;
    final volumeFactor = _volumeResponseCurve(avgSets);
    final nutritionFactor = _nutritionFactor(user);
    final ageFactor = user.age < 30 ? 1.0 : (user.age < 40 ? 0.9 : 0.8);

    final weeklyGain = weeklyPotential * volumeFactor * nutritionFactor * ageFactor * adherence;
    return weeklyGain * weeks;
  }

  static double _volumeResponseCurve(int setsPerWeek) {
    if (setsPerWeek < 5) return setsPerWeek / 10.0;
    if (setsPerWeek < 10) return 0.5 + (setsPerWeek - 5) * 0.08;
    if (setsPerWeek < 20) return 0.9 + (setsPerWeek - 10) * 0.02;
    return 1.1;
  }

  static double _nutritionFactor(UserProfile user) {
    final proteinRatio = (user.targetMacros.protein / (user.weightKg * 2.2)).clamp(0.5, 1.2);
    final calorieRatio = (user.targetCalories / user.tdee).clamp(0.8, 1.2);
    return (proteinRatio * 0.6 + calorieRatio * 0.4).clamp(0.5, 1.2);
  }

  /// Получить объём для уровня
  static Map<MuscleGroup, int> getVolumeForLevel(ExperienceLevel level) {
    switch (level) {
      case ExperienceLevel.beginner:
        return HypertrophyVolumeTables.beginnerVolume;
      case ExperienceLevel.intermediate:
        return HypertrophyVolumeTables.intermediateVolume;
      case ExperienceLevel.advanced:
        return HypertrophyVolumeAdvanced.advancedVolume;
      case ExperienceLevel.elite:
        return HypertrophyVolumeAdvanced.eliteVolume;
    }
  }
}