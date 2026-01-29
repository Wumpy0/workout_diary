import '../../../../core/database/app_database.dart';
import '../models/workout_model.dart';
import '../models/workout_exercise_model.dart';
import '../models/set_model.dart';
import '../../../exercises/data/models/exercise_model.dart';

class WorkoutRepository {
  final AppDatabase _database;
  
  final Map<int, _CachedWorkout> _workoutCache = {};
  final Map<String, _CachedStatistics> _statisticsCache = {};

  WorkoutRepository({required AppDatabase database}) : _database = database;

  AppDatabase get database => _database;

  Future<List<WorkoutModel>> getWorkoutsByUserId(int userId) async {
    final workouts = await _database.getWorkoutsByUserId(userId);
    return workouts.map(_workoutDataToModel).toList();
  }

  Future<List<WorkoutModel>> getWorkoutsByUserIdPaginated({
    required int userId,
    int page = 0,
    int pageSize = 20,
  }) async {
    final offset = page * pageSize;
    final workouts = await _database.getWorkoutsByUserIdPaginated(
      userId: userId,
      offset: offset,
      limit: pageSize,
    );
    return workouts.map(_workoutDataToModel).toList();
  }

  Stream<List<WorkoutModel>> watchWorkoutsByUserIdPaginated({
    required int userId,
    int page = 0,
    int pageSize = 20,
  }) {
    final offset = page * pageSize;
    return _database.watchWorkoutsByUserIdPaginated(
      userId: userId,
      offset: offset,
      limit: pageSize,
    ).map((workouts) => workouts.map(_workoutDataToModel).toList());
  }

  Stream<List<WorkoutModel>> watchWorkoutsByUserId(int userId) =>
    _database.watchWorkoutsByUserId(userId).map(
      (workouts) => workouts.map(_workoutDataToModel).toList(),
    );

  Future<WorkoutModel?> getWorkoutById(int workoutId) async {
    final workout = await _database.getWorkoutById(workoutId);
    return workout != null ? _workoutDataToModel(workout) : null;
  }

  Future<List<WorkoutModel>> getWorkoutsByDateRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await _database.getWorkoutsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
    return workouts.map(_workoutDataToModel).toList();
  }

  Future<bool> hasOngoingWorkout(int userId) async {
    final currentWorkout = await getCurrentWorkout(userId);
    return currentWorkout != null;
  }

  Future<WorkoutModel?> getCurrentWorkout(int userId) async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final workouts = await getWorkoutsByDateRange(
      userId: userId,
      startDate: todayStart,
      endDate: todayEnd,
    );

    try {
      return workouts.firstWhere((w) => w.completedAt == null);
    } catch (e) {
      return null;
    }
  }

  Future<int> createWorkout({
    required int userId,
    required DateTime date,
    required int duration,
    int? avgHeartRate,
    String? notes,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
  }) =>
    _database.createWorkout(
      userId: userId,
      date: date,
      duration: duration,
      avgHeartRate: avgHeartRate,
      notes: notes,
      volume: volume,
      intensityAvg: intensityAvg,
      fatigueAvg: fatigueAvg,
    );

  Future<bool> updateWorkout(WorkoutModel workout) =>
    _database.updateWorkout(_modelToWorkoutData(workout));

  Future<int> deleteWorkout(int workoutId) =>
    _database.deleteWorkout(workoutId);

  Future<List<WorkoutExerciseModel>> getExercisesInWorkout(int workoutId) async {
    final exercises = await _database.getExercisesInWorkout(workoutId);
    return exercises.map(_workoutExerciseDataToModel).toList();
  }

  Stream<List<WorkoutExerciseModel>> watchExercisesInWorkout(int workoutId) =>
    _database.watchExercisesInWorkout(workoutId).map(
      (exercises) => exercises.map(_workoutExerciseDataToModel).toList(),
    );

  Future<int> addExerciseToWorkout({
    required int workoutId,
    required int exerciseId,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
    String? notes,
  }) =>
    _database.addExerciseToWorkout(
      workoutId: workoutId,
      exerciseId: exerciseId,
      volume: volume,
      intensityAvg: intensityAvg,
      fatigueAvg: fatigueAvg,
      notes: notes,
    );

  Future<int> removeExerciseFromWorkout(int workoutExerciseId) =>
    _database.removeExerciseFromWorkout(workoutExerciseId);

  Future<List<SetModel>> getSetsForExercise(int workoutExerciseId) async {
    final sets = await _database.getSetsForExercise(workoutExerciseId);
    return sets.map(_setDataToModel).toList();
  }

  Stream<List<SetModel>> watchSetsForExercise(int workoutExerciseId) =>
    _database.watchSetsForExercise(workoutExerciseId).map(
      (sets) => sets.map(_setDataToModel).toList(),
    );

  Future<int> addSet({
    required int workoutExerciseId,
    required double weight,
    required int reps,
    int? restTime,
    String? notes,
  }) =>
    _database.addSet(
      workoutExerciseId: workoutExerciseId,
      weight: weight,
      reps: reps,
      restTime: restTime,
      notes: notes,
    );

  Future<bool> updateSet(SetModel set) =>
    _database.updateSet(_modelToSetData(set));

  Future<int> deleteSet(int setId) =>
    _database.deleteSet(setId);

  Future<CompleteWorkout?> getCompleteWorkout(int workoutId) async {
    final workout = await getWorkoutById(workoutId);
    if (workout == null) return null;

    final exercisesList = <CompleteWorkoutExercise>[];
    final workoutExercises = await getExercisesInWorkout(workoutId);

    for (final we in workoutExercises) {
      final sets = await getSetsForExercise(we.workoutExerciseId);
      
      // Load real exercise data from database
      final exerciseData = await _database.getExerciseById(we.exerciseId);
      final exercise = exerciseData != null
          ? ExerciseModel(
              exerciseId: exerciseData.exerciseId,
              name: exerciseData.name,
              muscleGroup: exerciseData.muscleGroup,
              type: exerciseData.type,
              description: exerciseData.description,
              createdAt: exerciseData.createdAt,
            )
          : ExerciseModel(
              exerciseId: we.exerciseId,
              name: 'Упражнение ${we.exerciseId}',
              muscleGroup: 'Unknown',
              type: 'Unknown',
              createdAt: DateTime.now(),
            );

      exercisesList.add(CompleteWorkoutExercise(
        workoutExerciseId: we.workoutExerciseId,
        exercise: exercise,
        volume: we.volume,
        intensityAvg: we.intensityAvg,
        fatigueAvg: we.fatigueAvg,
        sets: sets,
      ));
    }

    return CompleteWorkout(
      workout: workout,
      exercises: exercisesList,
    );
  }

  Future<CompleteWorkout?> getCompleteWorkoutCached(int workoutId) async {
    if (_workoutCache.containsKey(workoutId)) {
      final cached = _workoutCache[workoutId]!;
      if (!cached.isExpired) {
        return cached.workout;
      } else {
        _workoutCache.remove(workoutId);
      }
    }

    final result = await _database.getCompleteWorkoutOptimized(workoutId);
    if (result.isEmpty) return null;

    final workout = _workoutDataToModel(result['workout'] as WorkoutData);
    final exercisesList = <CompleteWorkoutExercise>[];

    for (final exData in result['exercises'] as List) {
      final exerciseInfo = exData as Map<String, dynamic>;
      final sets = (exerciseInfo['sets'] as List)
          .cast<SetData>()
          .map(_setDataToModel)
          .toList();

      exercisesList.add(CompleteWorkoutExercise(
        workoutExerciseId: exerciseInfo['workout_exercise_id'] as int,
        exercise: ExerciseModel(
          exerciseId: (exerciseInfo['exercise'] as ExerciseData).exerciseId,
          name: (exerciseInfo['exercise'] as ExerciseData).name,
          muscleGroup: (exerciseInfo['exercise'] as ExerciseData).muscleGroup,
          type: (exerciseInfo['exercise'] as ExerciseData).type,
          createdAt: (exerciseInfo['exercise'] as ExerciseData).createdAt,
        ),
        volume: exerciseInfo['volume'] as double,
        intensityAvg: exerciseInfo['intensity_avg'] as double,
        fatigueAvg: exerciseInfo['fatigue_avg'] as double,
        sets: sets,
      ));
    }

    final complete = CompleteWorkout(
      workout: workout,
      exercises: exercisesList,
    );

    _workoutCache[workoutId] = _CachedWorkout(
      workout: complete,
      cachedAt: DateTime.now(),
    );

    return complete;
  }

  void invalidateWorkoutCache(int workoutId) {
    _workoutCache.remove(workoutId);
  }

  void clearAllCaches() {
    _workoutCache.clear();
    _statisticsCache.clear();
  }

  Future<int> createWorkoutWithExercises({
    required int userId,
    required DateTime date,
    required int duration,
    required List<Map<String, dynamic>> exercises,
    String? notes,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
  }) =>
    _database.createWorkoutWithExercisesTransaction(
      userId: userId,
      date: date,
      duration: duration,
      exercises: exercises,
      notes: notes,
      volume: volume,
      intensityAvg: intensityAvg,
      fatigueAvg: fatigueAvg,
    );

  Future<List<int>> addSetsBatch({
    required int workoutExerciseId,
    required List<Map<String, dynamic>> sets,
  }) =>
    _database.addSetsBatch(
      workoutExerciseId: workoutExerciseId,
      sets: sets,
    );

  Future<void> deleteWorkoutCascade(int workoutId) async {
    await _database.deleteWorkoutCascadeTransaction(workoutId);
    invalidateWorkoutCache(workoutId);
  }

  Future<WorkoutStatistics> getStatisticsForPeriod({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final workouts = await getWorkoutsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    int totalDuration = 0;
    double totalVolume = 0;
    double totalIntensity = 0;
    int totalSets = 0;

    for (final workout in workouts) {
      totalDuration += workout.duration;
      totalVolume += workout.volume;
      totalIntensity += workout.intensityAvg;

      final exercises = await getExercisesInWorkout(workout.workoutId);
      for (final exercise in exercises) {
        final sets = await getSetsForExercise(exercise.workoutExerciseId);
        totalSets += sets.length;
      }
    }

    return WorkoutStatistics(
      totalWorkouts: workouts.length,
      totalDuration: totalDuration,
      totalVolume: totalVolume,
      averageIntensity: workouts.isEmpty ? 0 : totalIntensity / workouts.length,
      totalSets: totalSets,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<WorkoutStatistics> getStatisticsForPeriodCached({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final cacheKey = '$userId:${startDate.toString()}:${endDate.toString()}';

    if (_statisticsCache.containsKey(cacheKey)) {
      final cached = _statisticsCache[cacheKey]!;
      if (!cached.isExpired) {
        return cached.stats;
      } else {
        _statisticsCache.remove(cacheKey);
      }
    }

    final stats = await getStatisticsForPeriod(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    _statisticsCache[cacheKey] = _CachedStatistics(
      stats: stats,
      cachedAt: DateTime.now(),
    );

    return stats;
  }

  WorkoutModel _workoutDataToModel(WorkoutData data) => WorkoutModel(
    workoutId: data.workoutId,
    userId: data.userId,
    date: data.date,
    duration: data.duration,
    avgHeartRate: data.avgHeartRate,
    notes: data.notes,
    volume: data.volume,
    intensityAvg: data.intensityAvg,
    fatigueAvg: data.fatigueAvg,
    createdAt: data.createdAt,
    completedAt: data.completedAt,
  );

  WorkoutData _modelToWorkoutData(WorkoutModel model) => WorkoutData(
    workoutId: model.workoutId,
    userId: model.userId,
    date: model.date,
    duration: model.duration,
    avgHeartRate: model.avgHeartRate,
    notes: model.notes,
    volume: model.volume,
    intensityAvg: model.intensityAvg,
    fatigueAvg: model.fatigueAvg,
    createdAt: model.createdAt,
    completedAt: model.completedAt,
  );

  WorkoutExerciseModel _workoutExerciseDataToModel(WorkoutExerciseData data) =>
    WorkoutExerciseModel(
      workoutExerciseId: data.workoutExerciseId,
      workoutId: data.workoutId,
      exerciseId: data.exerciseId,
      volume: data.volume,
      intensityAvg: data.intensityAvg,
      fatigueAvg: data.fatigueAvg,
      notes: data.notes,
      createdAt: data.createdAt,
    );

  SetModel _setDataToModel(SetData data) => SetModel(
    setId: data.setId,
    workoutExerciseId: data.workoutExerciseId,
    weight: data.weight,
    reps: data.reps,
    restTime: data.restTime,
    notes: data.notes,
    createdAt: data.createdAt,
  );

  SetData _modelToSetData(SetModel model) => SetData(
    setId: model.setId,
    workoutExerciseId: model.workoutExerciseId,
    weight: model.weight,
    reps: model.reps,
    restTime: model.restTime,
    notes: model.notes,
    createdAt: model.createdAt,
  );
}

class _CachedWorkout {
  final CompleteWorkout workout;
  final DateTime cachedAt;
  static const Duration ttl = Duration(minutes: 5);

  _CachedWorkout({
    required this.workout,
    required this.cachedAt,
  });

  bool get isExpired => DateTime.now().difference(cachedAt) > ttl;
}

class _CachedStatistics {
  final WorkoutStatistics stats;
  final DateTime cachedAt;
  static const Duration ttl = Duration(hours: 1);

  _CachedStatistics({
    required this.stats,
    required this.cachedAt,
  });

  bool get isExpired => DateTime.now().difference(cachedAt) > ttl;
}

class CompleteWorkout {
  final WorkoutModel workout;
  final List<CompleteWorkoutExercise> exercises;

  CompleteWorkout({
    required this.workout,
    required this.exercises,
  });
}

class CompleteWorkoutExercise {
  final int workoutExerciseId;
  final ExerciseModel exercise;
  final double volume;
  final double intensityAvg;
  final double fatigueAvg;
  final List<SetModel> sets;

  CompleteWorkoutExercise({
    required this.workoutExerciseId,
    required this.exercise,
    required this.volume,
    required this.intensityAvg,
    required this.fatigueAvg,
    required this.sets,
  });
}

class WorkoutStatistics {
  final int totalWorkouts;
  final int totalDuration;
  final double totalVolume;
  final double averageIntensity;
  final int totalSets;
  final DateTime startDate;
  final DateTime endDate;

  WorkoutStatistics({
    required this.totalWorkouts,
    required this.totalDuration,
    required this.totalVolume,
    required this.averageIntensity,
    required this.totalSets,
    required this.startDate,
    required this.endDate,
  });

  int get averageDuration =>
    totalWorkouts == 0 ? 0 : (totalDuration / totalWorkouts).toInt();

  String get averageIntensityPercent => averageIntensity.toStringAsFixed(1);

  @override
  String toString() =>
    'WorkoutStatistics(workouts: $totalWorkouts, duration: $totalDuration min, volume: $totalVolume kg)';
}
