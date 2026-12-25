import '../value_objects/index.dart';

/// Профиль пользователя — центральная сущность для персонализации
class UserProfile {
  final String id;
  final String name;
  final Gender gender;
  final DateTime birthDate;
  final double heightCm;
  double weightKg;
  final double? bodyFatPercent;
  final ExperienceLevel experienceLevel;
  final Goal primaryGoal;
  final TrainingLocation preferredLocation;
  final List<String> availableEquipment;
  final int daysPerWeek;
  final int minutesPerSession;
  final List<MuscleGroup> priorityMuscles;
  final List<MuscleGroup> injuredMuscles;
  final DietApproach dietPreference;
  final List<String> foodAllergies;
  final List<String> foodDislikes;
  final double? targetWeightKg;
  final double? targetBodyFatPercent;
  final DateTime createdAt;
  DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.birthDate,
    required this.heightCm,
    required this.weightKg,
    this.bodyFatPercent,
    required this.experienceLevel,
    required this.primaryGoal,
    required this.preferredLocation,
    this.availableEquipment = const [],
    required this.daysPerWeek,
    required this.minutesPerSession,
    this.priorityMuscles = const [],
    this.injuredMuscles = const [],
    required this.dietPreference,
    this.foodAllergies = const [],
    this.foodDislikes = const [],
    this.targetWeightKg,
    this.targetBodyFatPercent,
    required this.createdAt,
    required this.updatedAt,
  });

  int get age => DateTime.now().difference(birthDate).inDays ~/ 365;

  /// BMR по Миффлину-Сан Жеору
  double get bmr {
    if (gender == Gender.male) {
      return 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
    } else {
      return 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
    }
  }

  /// TDEE (Total Daily Energy Expenditure)
  double get tdee {
    double activityMultiplier;
    switch (experienceLevel) {
      case ExperienceLevel.beginner:
        activityMultiplier = daysPerWeek <= 2 ? 1.375 : 1.45;
        break;
      case ExperienceLevel.intermediate:
        activityMultiplier = daysPerWeek <= 3 ? 1.55 : 1.65;
        break;
      case ExperienceLevel.advanced:
        activityMultiplier = daysPerWeek <= 4 ? 1.7 : 1.8;
        break;
      case ExperienceLevel.elite:
        activityMultiplier = 1.9;
        break;
    }
    return bmr * activityMultiplier;
  }

  /// Целевые калории в зависимости от цели
  double get targetCalories {
    switch (primaryGoal) {
      case Goal.hypertrophy:
        return tdee + 200 + (weightKg * 2);
      case Goal.fatLoss:
        return tdee - 500;
      case Goal.balance:
        return tdee;
    }
  }
}