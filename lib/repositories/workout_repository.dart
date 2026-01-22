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
class WorkoutRepository {
  final AppDatabase _database;

  WorkoutRepository({required AppDatabase database}) : _database = database;

  // ──────────────────────────────────────────────────────────────────
  // WORKOUT METHODS
  // ──────────────────────────────────────────────────────────────────

  /// Получить все тренировки пользователя
  Future<List<WorkoutModel>> getWorkoutsByUserId(int userId) async {
    final workouts = await _database.getWorkoutsByUserId(userId);
    return workouts.map(_workoutDataToModel).toList();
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
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final workouts = await getWorkoutsByDateRange(
      userId: userId,
      startDate: todayStart,
      endDate: todayEnd,
    );

    // Предполагаем, что незавершённая тренировка - это та, у которой нет completedAt
    // Для этого нужно добавить поле completedAt в WorkoutModel (если его нет)
    // Пока используем простую логику: если есть тренировка за сегодня, она активна
    return workouts.isNotEmpty;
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

    return workouts.isNotEmpty ? workouts.first : null;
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
