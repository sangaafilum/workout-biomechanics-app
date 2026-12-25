import 'training_enums.dart';

/// Процент от 1RM
class Intensity {
  final double percentOf1RM;

  const Intensity(this.percentOf1RM);

  factory Intensity.fromPercent(double percent) => Intensity(percent / 100);
  factory Intensity.fromDecimal(double decimal) => Intensity(decimal);

  double get asPercent => percentOf1RM * 100;

  int get estimatedReps {
    if (percentOf1RM >= 0.95) return 1;
    if (percentOf1RM >= 0.90) return 2;
    if (percentOf1RM >= 0.85) return 3;
    if (percentOf1RM >= 0.80) return 4;
    if (percentOf1RM >= 0.75) return 5;
    if (percentOf1RM >= 0.70) return 6;
    if (percentOf1RM >= 0.65) return 8;
    if (percentOf1RM >= 0.60) return 10;
    if (percentOf1RM >= 0.55) return 12;
    if (percentOf1RM >= 0.50) return 15;
    return 20;
  }

  TrainingZone get zone {
    if (percentOf1RM >= 0.90) return TrainingZone.maximalStrength;
    if (percentOf1RM >= 0.80) return TrainingZone.strength;
    if (percentOf1RM >= 0.70) return TrainingZone.hypertrophy;
    if (percentOf1RM >= 0.60) return TrainingZone.hypertrophyEndurance;
    if (percentOf1RM >= 0.50) return TrainingZone.muscularEndurance;
    return TrainingZone.recovery;
  }

  @override
  String toString() => '${asPercent.toStringAsFixed(0)}% 1RM';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Intensity && percentOf1RM == other.percentOf1RM;

  @override
  int get hashCode => percentOf1RM.hashCode;
}

enum TrainingZone {
  maximalStrength,
  strength,
  hypertrophy,
  hypertrophyEndurance,
  muscularEndurance,
  recovery,
}

/// Объём тренировки (наборы × повторы × вес)
class Volume {
  final int sets;
  final int reps;
  final double weightKg;

  const Volume({
    required this.sets,
    required this.reps,
    required this.weightKg,
  });

  double get tonnage => sets * reps * weightKg;
  double get effectiveSets => sets.toDouble();

  Volume copyWith({int? sets, int? reps, double? weightKg}) => Volume(
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
  );

  @override
  String toString() => '${sets}x${reps}x${weightKg}kg = ${tonnage.toStringAsFixed(1)}kg';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Volume &&
          runtimeType == other.runtimeType &&
          sets == other.sets &&
          reps == other.reps &&
          weightKg == other.weightKg;

  @override
  int get hashCode => Object.hash(sets, reps, weightKg);
}

/// Ключ прогрессии (для периодизации)
enum ProgressionKey {
  linearWeight,
  doubleProgression,
  rpeBased,
  volumeWave,
  undulating,
  blockPeriodization,
  autoregulated,
}