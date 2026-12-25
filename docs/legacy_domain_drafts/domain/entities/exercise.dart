import '../value_objects/index.dart';

/// Упражнение с полной биомеханической информацией
class Exercise {
  final String id;
  final String name;
  final String nameEn;
  final List<MuscleGroup> primaryMuscles;      // Основные мышцы (прямые драйверы)
  final List<MuscleGroup> secondaryMuscles;    // Синергисты
  final List<MuscleGroup> stabilizers;         // Стабилизаторы
  final ExerciseClass exerciseClass;
  final ForceVector forceVector;
  final List<ContractionType> contractionTypes;
  final TrainingLocation requiredLocation;
  final List<String> requiredEquipment;        // пусто = только тело
  final List<String> alternativeEquipment;     // альтернативы
  final DifficultyLevel difficulty;
  final FiberTypeDominance primaryFiberType;   // для подбора реп-диапозона
  final RangeOfMotion rom;                     // Амплитуда
  final StrengthCurve strengthCurve;           // Кривая силы
  final double metabolicCost;                  // METs / калорийность
  final double cnsFatigue;                     // Усталость ЦНС (0-1)
  final double jointStress;                    // Нагрузка на суставы (0-1)
  final String? videoUrl;
  final String? gifUrl;
  final List<String> cues;                     // Технические подсказки
  final List<String> commonMistakes;
  final Map<MuscleGroup, double> muscleActivation; // % активации по ЭМГ
  final bool isUnilateral;
  final bool requiresSpotter;
  final String description;

  Exercise({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.stabilizers,
    required this.exerciseClass,
    required this.forceVector,
    required this.contractionTypes,
    required this.requiredLocation,
    required this.requiredEquipment,
    this.alternativeEquipment = const [],
    required this.difficulty,
    required this.primaryFiberType,
    required this.rom,
    required this.strengthCurve,
    required this.metabolicCost,
    required this.cnsFatigue,
    required this.jointStress,
    this.videoUrl,
    this.gifUrl,
    this.cues = const [],
    this.commonMistakes = const [],
    this.muscleActivation = const {},
    this.isUnilateral = false,
    this.requiresSpotter = false,
    required this.description,
  });

  /// Все задействованные мышцы
  List<MuscleGroup> get allMuscles => [
    ...primaryMuscles,
    ...secondaryMuscles,
    ...stabilizers,
  ];

  /// Подходит ли для локации
  bool isAvailableAt(TrainingLocation location, List<String> equipment) {
    if (requiredLocation == TrainingLocation.gym && location == TrainingLocation.home) {
      // Проверяем альтернативы
      return alternativeEquipment.any((e) => equipment.contains(e));
    }
    return requiredEquipment.every((e) => equipment.contains(e));
  }

  /// Оценка подходит ли под цель
  double suitabilityForGoal(Goal goal, Gender gender) {
    double score = 1.0;

    // Базовый скор по классу упражнения
    switch (goal) {
      case Goal.hypertrophy:
        if (exerciseClass == ExerciseClass.compound) score *= 1.2;
        if (exerciseClass == ExerciseClass.isolation) score *= 1.0;
        break;
      case Goal.fatLoss:
        if (exerciseClass == ExerciseClass.compound) score *= 1.3; // больше метаболизм
        if (metabolicCost > 6) score *= 1.1;
        break;
      case Goal.balance:
        score *= 1.0;
        break;
    }

    // Коррекция по полу (биомеханические отличия)
    if (gender == Gender.female) {
      // Женщины лучше восстанавливаются, больше объём, лучше изоляция
      if (exerciseClass == ExerciseClass.isolation) score *= 1.1;
      if (cnsFatigue > 0.7) score *= 0.9; // меньше ЦНС усталости
    } else {
      // Мужчины — больше абсолютная сила, больше компраунд
      if (exerciseClass == ExerciseClass.compound) score *= 1.1;
    }

    return score.clamp(0.1, 2.0);
  }

  /// Рекомендуемый реп-диапазон на основе типа волокон
  RepRange get recommendedRepRange {
    switch (primaryFiberType) {
      case FiberTypeDominance.fastTwitch:
        return const RepRange(min: 4, max: 8, optimal: 6);
      case FiberTypeDominance.slowTwitch:
        return const RepRange(min: 12, max: 20, optimal: 15);
      case FiberTypeDominance.mixed:
        return const RepRange(min: 8, max: 12, optimal: 10);
    }
  }

  /// Рекомендуемый темп
  Tempo get recommendedTempo {
    switch (exerciseClass) {
      case ExerciseClass.compound:
        return Tempo.strength;
      case ExerciseClass.isolation:
        return Tempo.hypertrophy;
      case ExerciseClass.accessory:
        return Tempo.metabolic;
      default:
        return Tempo.controlled;
    }
  }
}

/// Уровень сложности
enum DifficultyLevel { beginner, intermediate, advanced, elite }

/// Амплитуда движения
class RangeOfMotion {
  final double degrees; // или см для линейных
  final String description; // "full", "partial", "constant tension"

  const RangeOfMotion(this.degrees, this.description);

  static const full = RangeOfMotion(180, 'Full ROM');
  static const partial = RangeOfMotion(90, 'Partial ROM');
  static const constantTension = RangeOfMotion(120, 'Constant Tension');
}

/// Кривая силы упражнения
enum StrengthCurve {
  ascending,    // Тяжелее вверху (жим, присед)
  descending,   // Тяжелее внизу (тяга, подтягивания)
  bellShaped,   // Пик в середине (разводки)
  flat,         // Ровная (кабели)
  variable,     // Переменная (бенды, цепи)
}

/// Диапазон повторений
class RepRange {
  final int min;
  final int max;
  final int optimal;

  const RepRange({required this.min, required this.max, required this.optimal});

  bool contains(int reps) => reps >= min && reps <= max;
}