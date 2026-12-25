import 'dart:math';

class GeneratedExercise {
  final String id;
  final String name;
  final String tier;
  final int sets;
  final String reps;
  final int restSeconds;
  final String rir;
  final double suggestedWeightKg;

  GeneratedExercise({
    required this.id,
    required this.name,
    required this.tier,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.rir,
    required this.suggestedWeightKg,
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
    String location = 'gym',
    Map<String, double>? baseMaxWeights,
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
      final double baseW = _estimateBaseWeight(exData['id'] as String, isCompound, userWeightKg, baseMaxWeights);
      final double phaseMult = weekInCycle == 8
          ? 0.70
          : (weekInCycle <= 2 ? 0.80 : (weekInCycle <= 4 ? 0.92 : (weekInCycle == 6 ? 1.07 : 1.0)));
      final double blockMult = 1.0 + (blockIndex * 0.015);
      final double step = isCompound ? 2.5 : 1.0;
      final double suggestedW = ((baseW * phaseMult * blockMult) / step).round() * step;

      final String exName = location == 'home'
          ? '${exData['name']} (Home / Dumbbell)'
          : exData['name'] as String;

      exercises.add(GeneratedExercise(
        id: exData['id'] as String,
        name: exName,
        tier: exData['tier'] as String,
        sets: finalSets,
        reps: reps,
        restSeconds: restSec,
        rir: phase['rir'] as String,
        suggestedWeightKg: suggestedW.clamp(5.0, 300.0),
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

  double _estimateBaseWeight(String id, bool isCompound, double weightKg, Map<String, double>? maxes) {
    final m = maxes ?? {};
    if (id.contains('bench') || id.contains('chest')) return m['bench_press'] ?? weightKg * 0.75;
    if (id.contains('squat') || id.contains('leg_press')) return m['squat'] ?? weightKg * 1.0;
    if (id.contains('deadlift') || id.contains('rdl') || id.contains('hip_thrust')) return m['deadlift'] ?? weightKg * 1.1;
    if (id.contains('press') || id.contains('arnold')) return m['overhead_press'] ?? weightKg * 0.45;
    if (id.contains('row') || id.contains('pulldown')) return m['row'] ?? weightKg * 0.70;
    return isCompound ? weightKg * 0.6 : weightKg * 0.25;
  }
}
