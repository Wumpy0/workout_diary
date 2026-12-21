import '../../../../core/database/app_database.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_strength_input.dart';
import '../../domain/repositories/workout_repository.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final AppDatabase _database;

  WorkoutRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Stream<List<WorkoutStrengthInput>> watchWorkoutStrengthInputs() =>
      _database.watchWorkoutStrengthInputs();

  @override
  Future<int> addExerciseWithFirstSet({
    required int? workoutId,
    required int exerciseId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) =>
      _database.transaction(() async {
        final id = workoutId ?? await _database.createWorkout();
        final entryId = await _database.addExerciseToWorkout(
          workoutId: id,
          exerciseId: exerciseId,
        );
        return _database.addSet(
            workoutExerciseId: entryId,
            weight: weight,
            reps: reps,
            restTime: restTime,
            notes: notes);
      });

  @override
  Future<List<WorkoutEntity>> getWorkouts() async {
    final workouts = await _database.getWorkouts();
    return workouts.map(_workoutDataToEntity).toList();
  }

  @override
  Stream<List<WorkoutEntity>> watchWorkouts() => _database.watchWorkouts().map(
        (workouts) => workouts.map(_workoutDataToEntity).toList(),
      );

  @override
  Future<WorkoutEntity?> getWorkoutById(int workoutId) async {
    final workout = await _database.getWorkoutById(workoutId);
    return workout != null ? _workoutDataToEntity(workout) : null;
  }

  @override
  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await _database.getWorkoutsByDateRange(
      startDate: startDate,
      endDate: endDate,
    );
    return workouts.map(_workoutDataToEntity).toList();
  }

  @override
  Future<WorkoutEntity?> getCurrentWorkout() async {
    final workout = await _database.getCurrentWorkout();
    return workout != null ? _workoutDataToEntity(workout) : null;
  }

  @override
  Future<int> createWorkout({
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      _database.createWorkout(
        notes: notes,
        createdAt: createdAt,
        completedAt: completedAt,
      );

  @override
  Future<bool> updateWorkout(WorkoutEntity workout) =>
      _database.updateWorkout(_entityToWorkoutData(workout));

  @override
  Future<int> deleteWorkout(int workoutId) =>
      _database.deleteWorkout(workoutId);

  @override
  Future<List<WorkoutEntity>> getCompletedWorkouts() async {
    final workouts = await _database.getWorkouts();
    final completed = workouts.where((w) => w.completedAt != null).toList();
    return completed.map(_workoutDataToEntity).toList();
  }

  @override
  Stream<List<WorkoutEntity>> watchCompletedWorkouts() =>
      _database.watchWorkouts().map(
            (workouts) => workouts
                .where((w) => w.completedAt != null)
                .map(_workoutDataToEntity)
                .toList(),
          );

  /// Преобразовать WorkoutData из БД в WorkoutEntity
  WorkoutEntity _workoutDataToEntity(WorkoutData data) => WorkoutEntity(
        workoutId: data.workoutId,
        notes: data.notes,
        volume: data.volume,
        workoutExercises: null,
        createdAt: data.createdAt,
        completedAt: data.completedAt,
      );

  /// Преобразовать WorkoutEntity в WorkoutData для БД
  WorkoutData _entityToWorkoutData(WorkoutEntity entity) {
    final id = entity.workoutId;
    if (id == null) throw ArgumentError('Для обновления нужен ID тренировки');
    return WorkoutData(
      workoutId: id,
      duration: entity.duration,
      notes: entity.notes,
      volume: entity.volume,
      // Временные значения для обязательных полей Drift. updateWorkout их не записывает.
      intensityAvg: 0,
      fatigueAvg: 0,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
    );
  }
}
