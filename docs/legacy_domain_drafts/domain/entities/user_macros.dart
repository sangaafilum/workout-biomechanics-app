import '../value_objects/index.dart';
import 'user.dart';

extension UserProfileMacros on UserProfile {
  /// Целевые макронутриенты
  MacroNutrients get targetMacros {
    double proteinPerKg;
    double fatPercent;
    double carbPercent;

    switch (primaryGoal) {
      case Goal.hypertrophy:
        proteinPerKg = gender == Gender.male ? 2.2 : 2.0;
        fatPercent = 0.25;
        carbPercent = 0.55 - (proteinPerKg * 4 / targetCalories);
        break;
      case Goal.fatLoss:
        proteinPerKg = gender == Gender.male ? 2.6 : 2.4;
        fatPercent = 0.25;
        carbPercent = 1.0 - (proteinPerKg * 4 / targetCalories) - fatPercent;
        break;
      case Goal.balance:
        proteinPerKg = gender == Gender.male ? 1.8 : 1.6;
        fatPercent = 0.30;
        carbPercent = 1.0 - (proteinPerKg * 4 / targetCalories) - fatPercent;
        break;
    }

    final protein = weightKg * proteinPerKg;
    final fats = (targetCalories * fatPercent) / 9;
    final carbs = (targetCalories * carbPercent) / 4;

    return MacroNutrients(
      protein: protein,
      fats: fats,
      carbs: carbs,
    );
  }

  /// ИМТ
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  /// FFMI (Fat-Free Mass Index) — если известен % жира
  double? get ffmi {
    if (bodyFatPercent == null) return null;
    final lbm = weightKg * (1 - bodyFatPercent! / 100);
    return lbm / ((heightCm / 100) * (heightCm / 100)) + 6.1 * (1.8 - heightCm / 100);
  }

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? bodyFatPercent,
    ExperienceLevel? experienceLevel,
    Goal? primaryGoal,
    TrainingLocation? preferredLocation,
    List<String>? availableEquipment,
    int? daysPerWeek,
    int? minutesPerSession,
    List<MuscleGroup>? priorityMuscles,
    List<MuscleGroup>? injuredMuscles,
    DietApproach? dietPreference,
    List<String>? foodAllergies,
    List<String>? foodDislikes,
    double? targetWeightKg,
    double? targetBodyFatPercent,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      gender: gender,
      birthDate: birthDate,
      heightCm: heightCm,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      preferredLocation: preferredLocation ?? this.preferredLocation,
      availableEquipment: availableEquipment ?? this.availableEquipment,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      minutesPerSession: minutesPerSession ?? this.minutesPerSession,
      priorityMuscles: priorityMuscles ?? this.priorityMuscles,
      injuredMuscles: injuredMuscles ?? this.injuredMuscles,
      dietPreference: dietPreference ?? this.dietPreference,
      foodAllergies: foodAllergies ?? this.foodAllergies,
      foodDislikes: foodDislikes ?? this.foodDislikes,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetBodyFatPercent: targetBodyFatPercent ?? this.targetBodyFatPercent,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// Прогресс пользователя (замеры)
class BodyMeasurement {
  final DateTime date;
  final double weightKg;
  final double? bodyFatPercent;
  final Map<MuscleGroup, double>? circumferences;
  final Map<String, double>? skinfolds;
  final String? photoFrontUrl;
  final String? photoSideUrl;
  final String? photoBackUrl;

  BodyMeasurement({
    required this.date,
    required this.weightKg,
    this.bodyFatPercent,
    this.circumferences,
    this.skinfolds,
    this.photoFrontUrl,
    this.photoSideUrl,
    this.photoBackUrl,
  });
}