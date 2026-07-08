import '../../../../core/database/app_database.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/repositories/workout_repository.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final AppDatabase _database;

  WorkoutRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<List<WorkoutEntity>> getWorkoutsByUserId(int userId) async {
    final workouts = await _database.getWorkoutsByUserId(userId);
    return workouts.map(_workoutDataToEntity).toList();
  }

  @override
  Stream<List<WorkoutEntity>> watchWorkoutsByUserId(int userId) =>
    _database.watchWorkoutsByUserId(userId).map(
      (workouts) => workouts.map(_workoutDataToEntity).toList(),
    );

  @override
  Future<WorkoutEntity?> getWorkoutById(int workoutId) async {
    final workout = await _database.getWorkoutById(workoutId);
    return workout != null ? _workoutDataToEntity(workout) : null;
  }

  @override
  Future<List<WorkoutEntity>> getWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await _database.getWorkoutsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
    return workouts.map(_workoutDataToEntity).toList();
  }

  @override
  Future<WorkoutEntity?> getCurrentWorkout(int userId) async {
    final workout = await _database.getCurrentWorkout(userId);
    return workout != null ? _workoutDataToEntity(workout) : null;
  }

  @override
  Future<int> createWorkout({
    required int userId,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
    _database.createWorkout(
      userId: userId,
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
  Future<List<WorkoutEntity>> getCompletedWorkouts(int userId) async {
    final workouts = await _database.getWorkoutsByUserId(userId);
    final completed = workouts.where((w) => w.completedAt != null).toList();
    return completed.map(_workoutDataToEntity).toList();
  }

  @override
  Stream<List<WorkoutEntity>> watchCompletedWorkouts(int userId) =>
    _database.watchWorkoutsByUserId(userId).map(
      (workouts) => workouts
          .where((w) => w.completedAt != null)
          .map(_workoutDataToEntity)
          .toList(),
    );

  @override
  Future<List<WorkoutEntity>> getCompletedWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await _database.getWorkoutsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
    final completed = workouts.where((w) => w.completedAt != null).toList();
    return completed.map(_workoutDataToEntity).toList();
  }

  /// Преобразовать WorkoutData из БД в WorkoutEntity
  WorkoutEntity _workoutDataToEntity(WorkoutData data) => WorkoutEntity(
    workoutId: data.workoutId,
    userId: data.userId,
    duration: data.duration,
    notes: data.notes,
    volume: data.volume,
    intensityAvg: data.intensityAvg,
    fatigueAvg: data.fatigueAvg,
    createdAt: data.createdAt,
    completedAt: data.completedAt,
  );

  /// Преобразовать WorkoutEntity в WorkoutData для БД
  WorkoutData _entityToWorkoutData(WorkoutEntity entity) => WorkoutData(
    workoutId: entity.workoutId,
    userId: entity.userId,
    duration: entity.duration,
    notes: entity.notes,
    volume: entity.volume,
    intensityAvg: entity.intensityAvg,
    fatigueAvg: entity.fatigueAvg,
    createdAt: entity.createdAt,
    completedAt: entity.completedAt,
  );
}
