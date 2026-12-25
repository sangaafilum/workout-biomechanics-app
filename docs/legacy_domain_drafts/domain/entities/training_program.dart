import '../value_objects/index.dart';
import 'program.dart';
import 'user.dart';

/// Стратегия разгрузки
enum DeloadStrategy {
  volumeReduction,
  intensityReduction,
  fullRest,
  activeRecovery,
  frequencyReduction,
}

/// Программа тренировок
class TrainingProgram {
  final String id;
  final String name;
  final String description;
  final Goal goal;
  final Gender gender;
  final TrainingLocation location;
  final ExperienceLevel minLevel;
  final ExperienceLevel maxLevel;
  final int durationWeeks;
  final int daysPerWeek;
  final List<Mesocycle> mesocycles;
  final List<String> requiredEquipment;
  final Map<MuscleGroup, int> weeklyVolume;
  final double estimatedHoursPerWeek;
  final String author;
  final bool isScientific;
  final List<String> references;

  TrainingProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.gender,
    required this.location,
    required this.minLevel,
    required this.maxLevel,
    required this.durationWeeks,
    required this.daysPerWeek,
    required this.mesocycles,
    this.requiredEquipment = const [],
    this.weeklyVolume = const {},
    this.estimatedHoursPerWeek = 0,
    this.author = 'System',
    this.isScientific = true,
    this.references = const [],
  });

  bool isSuitableFor(UserProfile user) {
    return user.gender == gender &&
        user.preferredLocation == location &&
        user.experienceLevel.index >= minLevel.index &&
        user.experienceLevel.index <= maxLevel.index &&
        user.daysPerWeek == daysPerWeek &&
        requiredEquipment.every((e) => user.availableEquipment.contains(e));
  }

  Microcycle? getMicrocycle(int week) {
    for (final meso in mesocycles) {
      if (week <= meso.weekCount) {
        return meso.microcycles.firstWhere(
          (m) => m.weekNumber == week,
          orElse: () => meso.microcycles.first,
        );
      }
      week -= meso.weekCount;
    }
    return null;
  }
}

/// Сплит (разделение мышц по дням)
enum WorkoutSplit {
  fullBody,
  upperLower,
  pushPullLegs,
  pushPull,
  bodyPart,
  hybrid,
  specialization,
}