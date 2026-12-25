import '../datasources/local_exercise_datasource.dart';

class PlannedExercise {
  final ExerciseItem exercise;
  final int sets;
  final String reps;
  final int restSeconds;

  const PlannedExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });
}

class DailyWorkoutPlan {
  final String splitTitle;
  final String mesocyclePhase;
  final List<PlannedExercise> exercises;
  final int estimatedMinutes;
  final int hydrationMl;

  const DailyWorkoutPlan({
    required this.splitTitle,
    required this.mesocyclePhase,
    required this.exercises,
    required this.estimatedMinutes,
    required this.hydrationMl,
  });
}

class WorkoutGeneratorService {
  static String _getMesocyclePhase(int weekNumber) {
    final weekInBlock = ((weekNumber - 1) % 8) + 1;
    if (weekInBlock <= 2) return 'Week $weekInBlock/8: Ramp-Up (RIR 2-3)';
    if (weekInBlock <= 6) return 'Week $weekInBlock/8: Progressive Overload (RIR 1-2)';
    if (weekInBlock == 7) return 'Week 7/8: Peak Intensity';
    return 'Week 8/8: Deload (-30% volume)';
  }

  static DailyWorkoutPlan generateToday({
    required String goal,
    required String gender,
    required String location,
    required double weightKg,
    required bool isDeload,
    required int weekNumber,
    required List<ExerciseItem> allExercises,
  }) {
    final weekInBlock = ((weekNumber - 1) % 8) + 1;
    final rotationBlock = (weekNumber - 1) ~/ 8;
    final phase = _getMesocyclePhase(weekNumber);

    int baseSets = 5; // 1 warmup + 4 working
    const String reps = '15';
    int restSeconds = gender == 'female' ? 35 : 45;

    if (isDeload || weekInBlock == 8) {
      baseSets = 3;
    }

    final filtered = allExercises.where((e) => e.location == location || e.location == 'both').toList();
    final offset = filtered.isEmpty ? 0 : (rotationBlock * 5) % filtered.length;
    final rotated = filtered.isEmpty
        ? <ExerciseItem>[]
        : [...filtered.skip(offset), ...filtered.take(offset)];
    final selected = rotated.take(5).toList();

    final planned = selected
        .map((ex) => PlannedExercise(
              exercise: ex,
              sets: baseSets,
              reps: reps,
              restSeconds: restSeconds,
            ))
        .toList();

    final totalSets = planned.fold<int>(0, (s, p) => s + p.sets);
    final interExerciseRest = (planned.length - 1).clamp(0, 10) * 180;
    final totalSeconds = (totalSets * 45) + (totalSets * restSeconds) + interExerciseRest + 300;
    final estimatedMinutes = (totalSeconds / 60).ceil();
    final hydrationMl = (weightKg * 11.0).round().clamp(500, 1500);

    return DailyWorkoutPlan(
      splitTitle: 'Periodized Split  |  ${goal.toUpperCase()}',
      mesocyclePhase: phase,
      exercises: planned,
      estimatedMinutes: estimatedMinutes,
      hydrationMl: hydrationMl,
    );
  }
}
