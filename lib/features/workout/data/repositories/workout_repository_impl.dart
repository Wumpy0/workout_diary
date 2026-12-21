import 'package:drift/drift.dart' show TypedResult;

import '../../../../core/database/app_database.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../domain/entities/workout_entity.dart';
import '../../domain/entities/workout_exercise_entity.dart';
import '../../domain/entities/workout_strength_input.dart';
import '../../domain/repositories/workout_repository.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final AppDatabase _database;

  WorkoutRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<WorkoutEntity?> getWorkoutWithDetails(int workoutId) async {
    return _singleWorkoutFromRows(
        await _database.getWorkoutWithDetails(workoutId));
  }

  @override
  Stream<WorkoutEntity?> watchCurrentWorkoutWithDetails() {
    return _database
        .watchCurrentWorkoutWithDetails()
        .map(_singleWorkoutFromRows);
  }

  @override
  Stream<List<WorkoutEntity>> watchCompletedWorkoutsWithDetails(
      DateTime start, DateTime end) {
    return _database
        .watchCompletedWorkoutsWithDetails(start, end)
        .map(_workoutsFromRows);
  }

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
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
      _database.createWorkout(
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

  WorkoutEntity? _singleWorkoutFromRows(List<TypedResult> rows) {
    final workouts = _workoutsFromRows(rows);
    return workouts.isEmpty ? null : workouts.single;
  }

  // Группируем по записи в тренировке, чтобы сохранить повторы одного упражнения.
  List<WorkoutEntity> _workoutsFromRows(List<TypedResult> rows) {
    final sessions = <int, WorkoutData>{};
    final items = <int, Map<int, (WorkoutExerciseData, ExerciseEntity)>>{};
    final sets = <int, List<SetEntity>>{};
    for (final row in rows) {
      final workout = row.readTable(_database.workouts);
      final id = workout.workoutId;
      sessions[id] = workout;
      final item = row.readTableOrNull(_database.workoutExercises);
      if (item == null) continue;
      final entry = item.workoutExerciseId;
      final entries = items[id] ??= {};
      if (!entries.containsKey(entry)) {
        final exercise = row.readTable(_database.exercises);
        entries[entry] = (
          item,
          ExerciseEntity(
              exerciseId: exercise.exerciseId,
              name: exercise.name,
              muscleGroup: exercise.muscleGroup,
              type: exercise.type,
              createdAt: exercise.createdAt,
              description: exercise.description)
        );
      }
      final set = row.readTableOrNull(_database.sets);
      if (set != null) {
        (sets[entry] ??= []).add(SetEntity(
            setId: set.setId,
            workoutExerciseId: entry,
            volume: set.volume,
            weight: set.weight,
            reps: set.reps,
            restTime: set.restTime,
            notes: set.notes));
      }
    }
    return [
      for (final w in sessions.values)
        _workoutDataToEntity(w, workoutExercises: [
          for (final (item, exercise) in (items[w.workoutId] ?? {}).values)
            WorkoutExerciseEntity(
                workoutExerciseId: item.workoutExerciseId,
                workoutId: w.workoutId,
                exerciseId: item.exerciseId,
                exercise: exercise,
                volume: item.volume,
                sets: sets[item.workoutExerciseId] ?? const []),
        ])
    ];
  }

  WorkoutEntity _workoutDataToEntity(WorkoutData data,
      {List<WorkoutExerciseEntity>? workoutExercises}) {
    return WorkoutEntity(
      workoutId: data.workoutId,
      volume: data.volume,
      workoutExercises: workoutExercises,
      createdAt: data.createdAt,
      completedAt: data.completedAt,
    );
  }

  /// Преобразовать WorkoutEntity в WorkoutData для БД
  WorkoutData _entityToWorkoutData(WorkoutEntity entity) {
    final id = entity.workoutId;
    if (id == null) throw ArgumentError('Для обновления нужен ID тренировки');
    return WorkoutData(
      workoutId: id,
      volume: entity.volume,
      // Drift требует значение, но updateWorkout обновляет только даты.
      intensityAvg: 0,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
    );
  }
}
