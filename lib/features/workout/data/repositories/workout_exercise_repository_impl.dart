import '../../../../core/database/app_database.dart';
import '../../domain/repositories/workout_exercise_repository.dart';
import '../../domain/entities/workout_exercise_entity.dart';

class WorkoutExerciseRepositoryImpl implements WorkoutExerciseRepository {
  final AppDatabase _database;

  WorkoutExerciseRepositoryImpl({required AppDatabase database})
      : _database = database;

  @override
  Future<List<WorkoutExerciseEntity>> getExercisesInWorkout(int workoutId) async {
    final exercises = await _database.getExercisesInWorkout(workoutId);
    return exercises.map(_workoutExerciseDataToRef).toList();
  }

  @override
  Stream<List<WorkoutExerciseEntity>> watchExercisesInWorkout(int workoutId) =>
      _database.watchExercisesInWorkout(workoutId).map(
        (exercises) => exercises.map(_workoutExerciseDataToRef).toList(),
      );

  @override
  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    String? notes,
  }) =>
      _database.addExerciseToWorkout(
        workoutId: workoutId,
        exerciseId: exerciseId,
        notes: notes,
      );

  @override
  Future<int> removeExerciseFromWorkout(int workoutExerciseId) =>
      _database.removeExerciseFromWorkout(workoutExerciseId);

  /// Преобразовать WorkoutExerciseData из БД в WorkoutExerciseEntity
  WorkoutExerciseEntity _workoutExerciseDataToRef(
    WorkoutExerciseData data,
  ) =>
      WorkoutExerciseEntity(
        workoutExerciseId: data.workoutExerciseId,
        workoutId: data.workoutId,
        exerciseId: data.exerciseId,
        volume: data.volume,
        intensityAvg: data.intensityAvg,
        fatigueAvg: data.fatigueAvg,
        notes: data.notes,
        createdAt: data.createdAt,
        sets: null
      );
}
