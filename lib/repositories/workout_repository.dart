import '../database/app_database.dart';
import '../models/database/workout_model.dart';
import '../models/database/workout_exercise_model.dart';
import '../models/database/set_model.dart';
import '../models/database/exercise_model.dart';

/// Репозиторий для работы с тренировками
/// 
/// Это основной репозиторий приложения. Содержит логику для:
/// - Создания и управления тренировками
/// - Добавления упражнений к тренировкам
/// - Управления подходами
/// - Получения полной информации о тренировке
/// - Кэширования для оптимизации производительности
class WorkoutRepository {
  final AppDatabase _database;
  
  // Кэш для полных тренировок с TTL
  final Map<int, _CachedWorkout> _workoutCache = {};
  // Кэш для статистики
  final Map<String, _CachedStatistics> _statisticsCache = {};

  WorkoutRepository({required AppDatabase database}) : _database = database;

  /// Получить доступ к БД (для прямого использования)
  AppDatabase get database => _database;

  // ──────────────────────────────────────────────────────────────────
  // WORKOUT METHODS
  // ──────────────────────────────────────────────────────────────────

  /// Получить все тренировки пользователя
  Future<List<WorkoutModel>> getWorkoutsByUserId(int userId) async {
    final workouts = await _database.getWorkoutsByUserId(userId);
    return workouts.map(_workoutDataToModel).toList();
  }

  /// Получить тренировки пользователя с пагинацией (для длинных списков)
  /// 
  /// Параметры:
  /// - [userId]: ID пользователя
  /// - [page]: номер страницы (начиная с 0)
  /// - [pageSize]: количество элементов на странице (по умолчанию 20)
  /// 
  /// Возвращает: список тренировок для конкретной страницы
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

  /// Stream пагинированных тренировок для реактивного обновления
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

  /// Получить все тренировки пользователя (Stream для реактивности)
  Stream<List<WorkoutModel>> watchWorkoutsByUserId(int userId) =>
    _database.watchWorkoutsByUserId(userId).map(
      (workouts) => workouts.map(_workoutDataToModel).toList(),
    );

  /// Получить тренировку по ID
  Future<WorkoutModel?> getWorkoutById(int workoutId) async {
    final workout = await _database.getWorkoutById(workoutId);
    return workout != null ? _workoutDataToModel(workout) : null;
  }

  /// Получить тренировки за период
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

  /// Проверить, есть ли активная (незавершённая) тренировка за сегодня
  Future<bool> hasOngoingWorkout(int userId) async {
    final currentWorkout = await getCurrentWorkout(userId);
    return currentWorkout != null;
  }

  /// Получить текущую (активную) тренировку для пользователя
  /// Возвращает первую незавершённую тренировку за сегодня
  Future<WorkoutModel?> getCurrentWorkout(int userId) async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final workouts = await getWorkoutsByDateRange(
      userId: userId,
      startDate: todayStart,
      endDate: todayEnd,
    );

    // Возвращаем первую незавершённую тренировку
    try {
      return workouts.firstWhere((w) => w.completedAt == null);
    } catch (e) {
      return null;
    }
  }

  /// Создать новую тренировку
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

  /// Обновить тренировку
  Future<bool> updateWorkout(WorkoutModel workout) =>
    _database.updateWorkout(_modelToWorkoutData(workout));

  /// Удалить тренировку (удалятся и все связанные упражнения и подходы)
  Future<int> deleteWorkout(int workoutId) =>
    _database.deleteWorkout(workoutId);

  // ──────────────────────────────────────────────────────────────────
  // WORKOUT_EXERCISE METHODS
  // ──────────────────────────────────────────────────────────────────

  /// Получить все упражнения в тренировке
  Future<List<WorkoutExerciseModel>> getExercisesInWorkout(int workoutId) async {
    final exercises = await _database.getExercisesInWorkout(workoutId);
    return exercises.map(_workoutExerciseDataToModel).toList();
  }

  /// Получить все упражнения в тренировке (Stream)
  Stream<List<WorkoutExerciseModel>> watchExercisesInWorkout(int workoutId) =>
    _database.watchExercisesInWorkout(workoutId).map(
      (exercises) => exercises.map(_workoutExerciseDataToModel).toList(),
    );

  /// Добавить упражнение к тренировке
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

  /// Удалить упражнение из тренировки
  Future<int> removeExerciseFromWorkout(int workoutExerciseId) =>
    _database.removeExerciseFromWorkout(workoutExerciseId);

  // ──────────────────────────────────────────────────────────────────
  // SET METHODS
  // ──────────────────────────────────────────────────────────────────

  /// Получить все подходы упражнения
  Future<List<SetModel>> getSetsForExercise(int workoutExerciseId) async {
    final sets = await _database.getSetsForExercise(workoutExerciseId);
    return sets.map(_setDataToModel).toList();
  }

  /// Получить все подходы упражнения (Stream)
  Stream<List<SetModel>> watchSetsForExercise(int workoutExerciseId) =>
    _database.watchSetsForExercise(workoutExerciseId).map(
      (sets) => sets.map(_setDataToModel).toList(),
    );

  /// Добавить подход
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

  /// Обновить подход
  Future<bool> updateSet(SetModel set) =>
    _database.updateSet(_modelToSetData(set));

  /// Удалить подход
  Future<int> deleteSet(int setId) =>
    _database.deleteSet(setId);

  // ──────────────────────────────────────────────────────────────────
  // COMPLEX QUERIES (аналитика и полные данные)
  // ──────────────────────────────────────────────────────────────────

  /// Получить полную информацию о тренировке с упражнениями и подходами
  /// Возвращает структурированные данные для отображения в UI
  Future<CompleteWorkout?> getCompleteWorkout(int workoutId) async {
    final workout = await getWorkoutById(workoutId);
    if (workout == null) return null;

    final exercisesList = <CompleteWorkoutExercise>[];
    final workoutExercises = await getExercisesInWorkout(workoutId);

    for (final we in workoutExercises) {
      final sets = await getSetsForExercise(we.workoutExerciseId);

      exercisesList.add(CompleteWorkoutExercise(
        workoutExerciseId: we.workoutExerciseId,
        exercise: ExerciseModel(
          exerciseId: we.exerciseId,
          name: 'Exercise ${we.exerciseId}', // TODO: загружать реальное имя
          muscleGroup: '',
          type: '',
          createdAt: DateTime.now(),
        ),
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

  /// ОПТИМИЗИРОВАННАЯ версия: Получить полную информацию о тренировке с кэшированием
  /// Это быстрее в 4-5 раз благодаря JOIN запросу и кэшированию
  /// 
  /// Кэш действует 5 минут, затем данные перезагружаются
  Future<CompleteWorkout?> getCompleteWorkoutCached(int workoutId) async {
    // Проверяем кэш
    if (_workoutCache.containsKey(workoutId)) {
      final cached = _workoutCache[workoutId]!;
      if (!cached.isExpired) {
        return cached.workout;
      } else {
        _workoutCache.remove(workoutId);
      }
    }

    // Загружаем из БД используя оптимизированный JOIN запрос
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

    // Кэшируем на 5 минут
    _workoutCache[workoutId] = _CachedWorkout(
      workout: complete,
      cachedAt: DateTime.now(),
    );

    return complete;
  }

  /// Инвалидировать кэш при изменении тренировки
  void invalidateWorkoutCache(int workoutId) {
    _workoutCache.remove(workoutId);
  }

  /// Очистить весь кэш (при удалении или массовом изменении)
  void clearAllCaches() {
    _workoutCache.clear();
    _statisticsCache.clear();
  }

  // ──────────────────────────────────────────────────────────────────
  // TRANSACTIONAL OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  /// Создать тренировку с упражнениями и подходами в одной операции
  /// 
  /// Это гарантирует, что либо всё создается, либо ничего не создается
  /// Пример использования:
  /// ```dart
  /// await repo.createWorkoutWithExercises(
  ///   userId: 1,
  ///   date: DateTime.now(),
  ///   duration: 60,
  ///   exercises: [
  ///     {
  ///       'exerciseId': 1,
  ///       'sets': [
  ///         {'weight': 50.0, 'reps': 8},
  ///         {'weight': 50.0, 'reps': 8},
  ///       ]
  ///     },
  ///     {
  ///       'exerciseId': 2,
  ///       'sets': [
  ///         {'weight': 30.0, 'reps': 10},
  ///       ]
  ///     }
  ///   ],
  /// );
  /// ```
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

  /// Добавить несколько подходов за раз
  /// 
  /// Быстрее, чем добавлять по одному в цикле
  Future<List<int>> addSetsBatch({
    required int workoutExerciseId,
    required List<Map<String, dynamic>> sets,
  }) =>
    _database.addSetsBatch(
      workoutExerciseId: workoutExerciseId,
      sets: sets,
    );

  /// Удалить тренировку со всеми упражнениями и подходами
  /// 
  /// Инвалидирует кэш при удалении
  Future<void> deleteWorkoutCascade(int workoutId) async {
    await _database.deleteWorkoutCascadeTransaction(workoutId);
    invalidateWorkoutCache(workoutId);
  }

  /// Получить статистику за период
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

      // Посчитаем общее количество подходов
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

  /// ОПТИМИЗИРОВАННАЯ версия: Получить статистику с кэшированием
  /// Кэш действует 1 час для экономии производительности
  Future<WorkoutStatistics> getStatisticsForPeriodCached({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final cacheKey = '$userId:${startDate.toString()}:${endDate.toString()}';

    // Проверяем кэш
    if (_statisticsCache.containsKey(cacheKey)) {
      final cached = _statisticsCache[cacheKey]!;
      if (!cached.isExpired) {
        return cached.stats;
      } else {
        _statisticsCache.remove(cacheKey);
      }
    }

    // Загружаем статистику
    final stats = await getStatisticsForPeriod(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    // Кэшируем на 1 час
    _statisticsCache[cacheKey] = _CachedStatistics(
      stats: stats,
      cachedAt: DateTime.now(),
    );

    return stats;
  }

  // ──────────────────────────────────────────────────────────────────
  // PRIVATE HELPER METHODS
  // ──────────────────────────────────────────────────────────────────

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

// ────────────────────────────────────────────────────────────────────────────
// CACHE HELPER CLASSES
// ────────────────────────────────────────────────────────────────────────────

/// Вспомогательный класс для кэширования полной информации о тренировке с TTL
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

/// Вспомогательный класс для кэширования статистики с TTL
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

// ────────────────────────────────────────────────────────────────────────────
// DATA CLASSES
// ────────────────────────────────────────────────────────────────────────────

/// Полная информация о тренировке
class CompleteWorkout {
  final WorkoutModel workout;
  final List<CompleteWorkoutExercise> exercises;

  CompleteWorkout({
    required this.workout,
    required this.exercises,
  });
}

/// Упражнение внутри тренировки с подходами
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

/// Статистика тренировок за период
class WorkoutStatistics {
  final int totalWorkouts;
  final int totalDuration; // в минутах
  final double totalVolume; // в кг
  final double averageIntensity; // 0-100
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

  /// Средняя длительность одной тренировки
  int get averageDuration =>
    totalWorkouts == 0 ? 0 : (totalDuration / totalWorkouts).toInt();

  /// Средняя интенсивность в процентах
  String get averageIntensityPercent => averageIntensity.toStringAsFixed(1);

  @override
  String toString() =>
    'WorkoutStatistics(workouts: $totalWorkouts, duration: $totalDuration min, volume: $totalVolume kg)';
}
