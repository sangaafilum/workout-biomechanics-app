import '../entities/exercise.dart';
import '../value_objects/index.dart';

/// Биомеханическая модель для анализа упражнений и подбора оптимальных
class BiomechanicsModel {
  /// Момент силы (torque) в суставе в зависимости от угла
  /// Возвращает нормализованный момент (0-1) для каждого угла (0-180°)
  static List<double> jointTorqueCurve({
    required ForceVector vector,
    required MuscleGroup targetMuscle,
    int resolution = 181,
  }) {
    final curve = <double>[];

    for (int angle = 0; angle < resolution; angle++) {
      final rad = angle * 3.14159 / 180;
      double torque = 0;

      switch (vector) {
        case ForceVector.verticalPush:
        case ForceVector.horizontalPush:
          // Пик в середине (плечо/локоть)
          torque = sin(rad); // синусоида
          break;
        case ForceVector.verticalPull:
        case ForceVector.horizontalPull:
          // Пик в растянутом положении
          torque = sin(rad * 0.8);
          break;
        case ForceVector.kneeDominant:
          // Присед: пик внизу (параллель)
          torque = angle < 90 ? sin(rad * 1.2) : sin(rad) * 0.7;
          break;
        case ForceVector.hipDominant:
          // Становая: пик в середине
          torque = sin(rad * 1.1);
          break;
        case ForceVector.lateral:
          // Разводки: пик в растяжении
          torque = sin(rad * 0.9);
          break;
        default:
          torque = sin(rad);
      }

      curve.add(torque.clamp(0, 1));
    }

    return curve;
  }

  /// Упражнения с лучшей кривой сопротивления для мышцы
  static List<Exercise> rankByResistanceCurve({
    required List<Exercise> exercises,
    required MuscleGroup targetMuscle,
  }) {
    final scored = exercises.map((ex) {
      final activation = ex.muscleActivation[targetMuscle] ?? 0.5;
      final curveMatch = _resistanceCurveMatch(ex, targetMuscle);
      final score = activation * 0.6 + curveMatch * 0.4;
      return _ScoredExercise(ex, score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((s) => s.exercise).toList();
  }

  static double _resistanceCurveMatch(Exercise ex, MuscleGroup muscle) {
    // Упрощённо: кабели/машины = плоская кривая = лучше для изоляции
    if (ex.requiredEquipment.any((e) => e.contains('cable') || e.contains('machine'))) {
      return 0.9;
    }
    // Гантели/штанга — зависит от вектора
    switch (ex.forceVector) {
      case ForceVector.lateral:
        return 0.7; // гравитация не идеальна для разводок
      case ForceVector.verticalPush:
      case ForceVector.horizontalPush:
        return 0.8;
      default:
        return 0.75;
    }
  }

  /// Анализ риска травмы для упражнения
  static InjuryRisk assessInjuryRisk({
    required Exercise exercise,
    required UserProfile user,
    required List<MuscleGroup> injuredMuscles,
    required Map<MuscleGroup, double> mobilityScores, // 0-1
  }) {
    double risk = 0;

    // Базовый риск упражнения
    risk += exercise.jointStress * 0.3;
    risk += exercise.cnsFatigue * 0.1;

    // Травмированные мышцы
    for (final m in injuredMuscles) {
      if (exercise.primaryMuscles.contains(m)) risk += 0.4;
      if (exercise.secondaryMuscles.contains(m)) risk += 0.2;
    }

    // Подвижность
    for (final m in exercise.primaryMuscles) {
      final mobility = mobilityScores[m] ?? 0.5;
      if (mobility < 0.4) risk += 0.2;
      else if (mobility < 0.6) risk += 0.1;
    }

    // Возраст и опыт
    if (user.age > 40) risk += 0.1;
    if (user.experienceLevel == ExperienceLevel.beginner) risk += 0.15;

    if (risk > 0.7) return InjuryRisk.high;
    if (risk > 0.4) return InjuryRisk.moderate;
    if (risk > 0.2) return InjuryRisk.low;
    return InjuryRisk.minimal;
  }

  /// Подбор альтернативы с меньшим риском
  static Exercise? findSaferAlternative({
    required Exercise original,
    required List<Exercise> available,
    required UserProfile user,
    required List<MuscleGroup> injuredMuscles,
    required Map<MuscleGroup, double> mobilityScores,
  }) {
    final alternatives = available
        .where((e) => e.primaryMuscles.any((m) => original.primaryMuscles.contains(m)))
        .where((e) => e.id != original.id)
        .toList();

    if (alternatives.isEmpty) return null;

    alternatives.sort((a, b) {
      final riskA = assessInjuryRisk(
        exercise: a, user: user, injuredMuscles: injuredMuscles, mobilityScores: mobilityScores);
      final riskB = assessInjuryRisk(
        exercise: b, user: user, injuredMuscles: injuredMuscles, mobilityScores: mobilityScores);
      return riskA.index.compareTo(riskB.index);
    });

    return alternatives.first;
  }

  /// Оптимальный порядок упражнений в тренировке
  static List<Exercise> optimizeExerciseOrder(List<Exercise> exercises) {
    // 1. Компаунд → изоляции
    // 2. Большие мышцы → малые
    // 3. Многосуставные → одноставенные
    // 4. Высокая ЦНС нагрузка → низкая
    // 5. Свободные веса → машины

    final sorted = List<Exercise>.from(exercises);
    sorted.sort((a, b) {
      // Приоритет: класс упражнения
      final classOrder = b.exerciseClass.index.compareTo(a.exerciseClass.index);
      if (classOrder != 0) return classOrder;

      // Потом: ЦНС усталость (сложные أولاً)
      final cnsOrder = b.cnsFatigue.compareTo(a.cnsFatigue);
      if (cnsOrder != 0) return cnsOrder;

      // Потом: количество мышц
      return b.primaryMuscles.length.compareTo(a.primaryMuscles.length);
    });

    return sorted;
  }
}

class _ScoredExercise {
  final Exercise exercise;
  final double score;
  _ScoredExercise(this.exercise, this.score);
}

enum InjuryRisk { minimal, low, moderate, high }