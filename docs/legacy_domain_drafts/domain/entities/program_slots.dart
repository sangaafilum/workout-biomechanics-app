import '../value_objects/index.dart';
import 'exercise.dart';

/// Слот упражнения в тренировке
class ExerciseSlot {
  final String id;
  final Exercise exercise;
  final int order;
  final int targetSets;
  final RepRange targetReps;
  final Intensity targetIntensity;
  final Tempo tempo;
  final RPE targetRPE;
  final RestPeriod restPeriod;
  final bool isSuperset;
  final String? supersetGroup;
  final List<SetLog> completedSets;
  final String? notes;

  ExerciseSlot({
    required this.id,
    required this.exercise,
    required this.order,
    required this.targetSets,
    required this.targetReps,
    required this.targetIntensity,
    required this.tempo,
    required this.targetRPE,
    required this.restPeriod,
    this.isSuperset = false,
    this.supersetGroup,
    this.completedSets = const [],
    this.notes,
  });

  Volume get prescribedVolume => Volume(
    sets: targetSets,
    reps: targetReps.optimal,
    weightKg: 0,
  );

  bool get isCompleted => completedSets.length >= targetSets;
}

/// Период отдыха
class RestPeriod {
  final int seconds;
  final RestType type;

  const RestPeriod(this.seconds, this.type);

  static const short = RestPeriod(60, RestType.incomplete);
  static const moderate = RestPeriod(120, RestType.moderate);
  static const long = RestPeriod(180, RestType.complete);
  static const veryLong = RestPeriod(300, RestType.full);

  String get formatted {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m > 0 && s > 0) return '${m}м ${s}с';
    if (m > 0) return '${m}м';
    return '${s}с';
  }
}

enum RestType { incomplete, moderate, complete, full }

/// Лог выполненного подхода
class SetLog {
  final int setNumber;
  final int reps;
  final double weightKg;
  final RPE actualRPE;
  final Tempo? actualTempo;
  final DateTime timestamp;
  final bool isWarmup;
  final String? notes;

  SetLog({
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    required this.actualRPE,
    this.actualTempo,
    required this.timestamp,
    this.isWarmup = false,
    this.notes,
  });

  Volume get volume => Volume(sets: 1, reps: reps, weightKg: weightKg);

  double get hypertrophyEffectiveness {
    if (actualRPE.value < 6) return 0.0;
    if (actualRPE.value >= 10) return 0.8;
    return (actualRPE.value - 5) / 4.0;
  }
}