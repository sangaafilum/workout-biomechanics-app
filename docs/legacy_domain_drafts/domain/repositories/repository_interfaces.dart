import '../entities/index.dart';
import '../value_objects/index.dart';

abstract class UserRepository {
  Future<UserProfile?> getCurrentUser();
  Future<void> saveUser(UserProfile user);
  Future<void> updateWeight(double weightKg);
  Future<void> updateBodyFat(double? bodyFatPercent);
  Future<List<BodyMeasurement>> getMeasurements();
  Future<void> addMeasurement(BodyMeasurement measurement);
  Future<void> deleteMeasurement(DateTime date);
}

abstract class ExerciseRepository {
  Future<List<Exercise>> getAllExercises();
  Future<List<Exercise>> getExercisesForMuscle(MuscleGroup muscle);
  Future<List<Exercise>> getExercisesForLocation(TrainingLocation location, List<String> equipment);
  Future<Exercise?> getExerciseById(String id);
  Future<List<Exercise>> searchExercises(String query);
  Future<List<Exercise>> getAlternativeExercises(Exercise original, List<String> availableEquipment);
}

abstract class ProgramRepository {
  Future<List<TrainingProgram>> getProgramsForUser(UserProfile user);
  Future<TrainingProgram?> getProgramById(String id);
  Future<TrainingProgram> generateCustomProgram(UserProfile user);
  Future<void> saveProgram(TrainingProgram program);
  Future<void> deleteProgram(String id);
  Future<Microcycle?> getCurrentMicrocycle(String programId, int currentWeek);
}

abstract class WorkoutRepository {
  Future<WorkoutSession?> getCurrentSession();
  Future<void> startSession(String programId, int week, int day);
  Future<void> logSet(String exerciseId, SetLog set);
  Future<void> completeExercise(String exerciseId);
  Future<void> finishSession();
  Future<List<WorkoutSession>> getHistory({int? limit});
  Future<WorkoutSession?> getSessionById(String id);
}