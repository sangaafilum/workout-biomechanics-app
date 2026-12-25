import '../value_objects/index.dart';
import 'exercise.dart';

/// Мезоцикл (блок тренировок 4-12 недель)
class Mesocycle {
  final String id;
  final String name;
  final int weekCount;
  final Goal goal;
  final MesocycleFocus focus;
  final List<Microcycle> microcycles;
  final ProgressionKey progressionModel;
  final DeloadStrategy deloadStrategy;

  Mesocycle({
    required this.id,
    required this.name,
    required this.weekCount,
    required this.goal,
    required this.focus,
    required this.microcycles,
    required this.progressionModel,
    required this.deloadStrategy,
  });
}

/// Фокус мезоцикла
enum MesocycleFocus {
  hypertrophy,
  strength,
  power,
  metabolic,
  specialization,
  deload,
  peaking,
  recomposition,
}

/// Микроцикл (неделя)
class Microcycle {
  final int weekNumber;
  final List<TrainingDay> trainingDays;
  final double volumeMultiplier;
  final double intensityMultiplier;

  Microcycle({
    required this.weekNumber,
    required this.trainingDays,
    this.volumeMultiplier = 1.0,
    this.intensityMultiplier = 1.0,
  });
}

/// Тренировочный день
class TrainingDay {
  final int dayIndex;
  final String name;
  final List<ExerciseSlot> exercises;
  final bool isRestDay;
  final String? notes;

  TrainingDay({
    required this.dayIndex,
    required this.name,
    required this.exercises,
    this.isRestDay = false,
    this.notes,
  });

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.targetSets);
  double get estimatedDuration => exercises.fold(0.0, (sum, e) => sum + e.estimatedMinutes);
}