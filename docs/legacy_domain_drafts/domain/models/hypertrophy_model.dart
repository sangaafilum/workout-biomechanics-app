import '../entities/user.dart';
import '../entities/exercise.dart';
import '../value_objects/index.dart';

/// Научная модель гипертрофии на основе современных исследований
/// (Schoenfeld, Helms, Nuckols, Krieger, etc.)
class HypertrophyModel {
  /// Расчёт еженедельного объёма (эффективных сетов) для мышечной группы
  static int calculateWeeklySets({
    required MuscleGroup muscle,
    required ExperienceLevel level,
    required Gender gender,
    required Goal goal,
    int? currentVolume,
  }) {
    final baseVolume = <ExperienceLevel, Map<MuscleGroup, int>>{
      ExperienceLevel.beginner: _beginnerVolume,
      ExperienceLevel.intermediate: _intermediateVolume,
      ExperienceLevel.advanced: _advancedVolume,
      ExperienceLevel.elite: _eliteVolume,
    }[level]!;

    int sets = baseVolume[muscle] ?? 10;

    if (gender == Gender.female) {
      sets = (sets * 1.15).round();
    }

    switch (goal) {
      case Goal.hypertrophy:
        break;
      case Goal.fatLoss:
        sets = (sets * 0.75).round();
        break;
      case Goal.balance:
        sets = (sets * 0.9).round();
        break;
    }

    if (currentVolume != null) {
      final maxIncrease = (currentVolume * 1.2).round();
      final minDecrease = (currentVolume * 0.8).round();
      sets = sets.clamp(minDecrease, maxIncrease);
    }

    return sets.clamp(_minVolumeForMuscle(muscle), _maxVolumeForMuscle(muscle));
  }

  /// Расчёт 1RM по подходу (Epley formula)
  static double estimate1RM(double weight, int reps, {RPE? rpe}) {
    if (reps <= 0) return weight;
    if (reps == 1) return weight;

    double estimated = weight * (1 + reps / 30.0);

    if (rpe != null) {
      final rpeMultiplier = 1.0 - (10 - rpe.value) * 0.03;
      estimated *= rpeMultiplier;
    }

    return estimated;
  }

  /// Расчёт рабочего веса для целевых репов и RPE
  static double calculateWorkingWeight({
    required double oneRM,
    required int targetReps,
    required RPE targetRPE,
  }) {
    double weight = oneRM / (1 + targetReps / 30.0);
    final rpeMultiplier = 1.0 - (10 - targetRPE.value) * 0.03;
    weight *= rpeMultiplier;
    return weight;
  }

  static int _minVolumeForMuscle(MuscleGroup m) {
    if (_isLargeMuscle(m)) return 6;
    if (_isMediumMuscle(m)) return 4;
    return 2;
  }

  static int _maxVolumeForMuscle(MuscleGroup m) {
    if (_isLargeMuscle(m)) return 25;
    if (_isMediumMuscle(m)) return 20;
    return 15;
  }

  static bool _isLargeMuscle(MuscleGroup m) =>
      [MuscleGroup.quadsRectusFemoris, MuscleGroup.quadsVastusLateralis,
       MuscleGroup.quadsVastusMedialis, MuscleGroup.quadsVastusIntermedius,
       MuscleGroup.glutesMaximus, MuscleGroup.latsUpper, MuscleGroup.latsLower,
       MuscleGroup.chestMiddle, MuscleGroup.chestUpper].contains(m);

  static bool _isMediumMuscle(MuscleGroup m) =>
      [MuscleGroup.hamstringsBicepsFemorisLong, MuscleGroup.hamstringsBicepsFemorisShort,
       MuscleGroup.hamstringsSemitendinosus, MuscleGroup.hamstringsSemimembranosus,
       MuscleGroup.frontDelt, MuscleGroup.sideDelt, MuscleGroup.rearDelt,
       MuscleGroup.tricepsLong, MuscleGroup.tricepsLateral, MuscleGroup.tricepsMedial,
       MuscleGroup.bicepsLong, MuscleGroup.bicepsShort, MuscleGroup.brachialis].contains(m);
}