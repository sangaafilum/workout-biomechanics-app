import 'dart:math';

class GeneratedExercise {
  final String id;
  final String name;
  final String tier;
  final int sets;
  final String reps;
  final int restSeconds;
  final String rir;

  GeneratedExercise({
    required this.id,
    required this.name,
    required this.tier,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.rir,
  });
}

class GeneratedWorkoutPlan {
  final int globalWeek;
  final int mesocycleBlock;
  final String phaseName;
  final String phaseNote;
  final String dayTitle;
  final List<GeneratedExercise> exercises;
  final int estimatedDurationMinutes;
  final int totalWaterMl;
  final String hydrationSchedule;
  final String progressionAdvice;

  GeneratedWorkoutPlan({
    required this.globalWeek,
    required this.mesocycleBlock,
    required this.phaseName,
    required this.phaseNote,
    required this.dayTitle,
    required this.exercises,
    required this.estimatedDurationMinutes,
    required this.totalWaterMl,
    required this.hydrationSchedule,
    required this.progressionAdvice,
  });
}

class PeriodizedWorkoutEngine {
  final Map<String, dynamic> config;

  PeriodizedWorkoutEngine(this.config);

  GeneratedWorkoutPlan generateDay({
    required int weekNumber,
    required int dayIndex,
    required String gender,
    required String goalKey,
    required double userWeightKg,
  }) {
    final int blockIndex = (weekNumber - 1) ~/ 8;
    final int weekInCycle = ((weekNumber - 1) % 8) + 1;

    final goal = config['goals'][goalKey] as Map<String, dynamic>;
    final phase = (config['mesocycle_phases'] as List)
        .firstWhere((p) => p['week'] == weekInCycle) as Map<String, dynamic>;

    final String templateKey = gender == 'female' ? 'female_4_days' : 'male_4_days';
    final dayTemplate = (config['split_templates'][templateKey] as List)
        .firstWhere((d) => d['day_index'] == dayIndex) as Map<String, dynamic>;

    final List<String> slots = List<String>.from(dayTemplate['slots'] as List);
    final pools = config['exercise_rotation_pools'] as Map<String, dynamic>;

    final int baseRest = gender == 'female'
        ? (goal['rest_sec_female'] as num).toInt()
        : (goal['rest_sec_male'] as num).toInt();
    final double volumeMult = (phase['volume_mult'] as num).toDouble();

    final List<GeneratedExercise> exercises = [];
    int totalSeconds = 300;
    final Map<String, int> slotUsageInDay = {};

    for (final slot in slots) {
      final List pool = pools[slot] as List;
      final int dayOffset = slotUsageInDay[slot] ?? 0;
      slotUsageInDay[slot] = dayOffset + 1;

      final int selectedIndex = (blockIndex + dayOffset) % pool.length;
      final exData = pool[selectedIndex] as Map<String, dynamic>;

      final bool isCompound = exData['tier'] == 'compound';
      final int baseSets = isCompound
          ? (goal['sets_compound'] as num).toInt()
          : (goal['sets_isolation'] as num).toInt();

      final int finalSets = max(2, (baseSets * volumeMult).round());
      final String reps = isCompound
          ? goal['reps_compound'] as String
          : goal['reps_isolation'] as String;

      final int restSec = weekInCycle == 8 ? (baseRest * 0.8).round() : baseRest;

      exercises.add(GeneratedExercise(
        id: exData['id'] as String,
        name: exData['name'] as String,
        tier: exData['tier'] as String,
        sets: finalSets,
        reps: reps,
        restSeconds: restSec,
        rir: phase['rir'] as String,
      ));

      totalSeconds += (finalSets * 45) + ((finalSets - 1) * restSec) + 90;
    }

    final int durationMinutes = (totalSeconds / 60).round();
    final double waterPerKg = (goal['water_ml_per_kg'] as num).toDouble();
    final double durationFactor = durationMinutes / 60.0;
    final int totalWaterMl = ((userWeightKg * waterPerKg * max(0.8, durationFactor)) / 50).round() * 50;
    const int sipIntervalMin = 12;
    final int sipsCount = max(3, durationMinutes ~/ sipIntervalMin);
    final int mlPerSip = (totalWaterMl / sipsCount).round();

    return GeneratedWorkoutPlan(
      globalWeek: weekNumber,
      mesocycleBlock: blockIndex + 1,
      phaseName: phase['name'] as String,
      phaseNote: phase['note'] as String,
      dayTitle: dayTemplate['title'] as String,
      exercises: exercises,
      estimatedDurationMinutes: durationMinutes,
      totalWaterMl: totalWaterMl,
      hydrationSchedule: 'Drink ~$mlPerSip ml every $sipIntervalMin min (between sets)',
      progressionAdvice: goal['progression_rule'] as String,
    );
  }
}
