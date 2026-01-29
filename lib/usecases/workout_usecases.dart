/// Бизнес-логика для работы с тренировками
/// 
/// Инкапсулирует всю логику управления тренировками:
/// - Создание и завершение тренировок
/// - Управление упражнениями в тренировке
/// - Вычисление метрик (время, объём, интенсивность)
/// - Валидация состояния тренировки

import '../models/database/workout_model.dart';
import '../repositories/workout_repository.dart';

class WorkoutUseCases {
  final WorkoutRepository _workoutRepository;

  WorkoutUseCases({
    required WorkoutRepository workoutRepository,
  })
      : _workoutRepository = workoutRepository;

  /// Начать новую тренировку
  /// 
  /// Создает новую запись тренировки для пользователя.
  /// Возвращает ID новой тренировки.
  Future<int> startNewWorkout(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      // Бизнес-логика: проверяем есть ли уже активная тренировка
      final activeWorkout = await _getActiveWorkout(userId);
      if (activeWorkout != null) {
        throw WorkoutException('У вас уже есть активная тренировка');
      }

      // Создаем новую тренировку
      final workoutId = await _workoutRepository.createWorkout(
        userId: userId,
        date: DateTime.now(),
        duration: 0, // Будет обновлено при завершении тренировки
      );

      return workoutId;
    } catch (e) {
      throw WorkoutException('Ошибка при начале тренировки: $e');
    }
  }

  /// Завершить активную тренировку
  /// 
  /// Вычисляет метрики и обновляет статус тренировки.
  Future<void> completeWorkout(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      // Получаем текущую тренировку
      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        throw WorkoutException('Тренировка не найдена');
      }

      // Бизнес-логика: проверяем что есть хотя бы одно упражнение
      final exercises = await _workoutRepository.getExercisesInWorkout(workoutId);
      if (exercises.isEmpty) {
        throw WorkoutException('Тренировка должна содержать минимум одно упражнение');
      }

      // Вычисляем метрики тренировки
      final metrics = await _calculateWorkoutMetrics(workoutId);

      // Обновляем тренировку с метриками
      final completedWorkout = WorkoutModel(
        workoutId: workout.workoutId,
        userId: workout.userId,
        date: workout.date,
        duration: metrics.duration,
        avgHeartRate: metrics.avgHeartRate,
        notes: workout.notes,
        volume: metrics.totalVolume,
        intensityAvg: metrics.avgIntensity,
        fatigueAvg: metrics.avgFatigue,
        completedAt: DateTime.now(),
        createdAt: workout.createdAt,
      );

      await _workoutRepository.updateWorkout(completedWorkout);
    } catch (e) {
      throw WorkoutException('Ошибка при завершении тренировки: $e');
    }
  }

  /// Получить активную тренировку пользователя
  /// 
  /// Возвращает текущую тренировку если она есть.
  Future<WorkoutModel?> getActiveWorkout(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      return await _getActiveWorkout(userId);
    } catch (e) {
      throw WorkoutException('Ошибка при получении активной тренировки: $e');
    }
  }

  /// Получить все тренировки пользователя
  Future<List<WorkoutModel>> getUserWorkouts(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
      
      // Бизнес-логика: сортируем по дате (новые в начале)
      workouts.sort((a, b) => b.date.compareTo(a.date));
      
      return workouts;
    } catch (e) {
      throw WorkoutException('Ошибка при загрузке тренировок: $e');
    }
  }

  /// Реактивный поток тренировок пользователя
  Stream<List<WorkoutModel>> watchUserWorkouts(int userId) {
    return _workoutRepository.watchWorkoutsByUserId(userId).map((workouts) {
      // Сортируем по дате
      workouts.sort((a, b) => b.date.compareTo(a.date));
      return workouts;
    });
  }

  /// Проверить есть ли активная тренировка у пользователя
  Future<bool> hasActiveWorkout(int userId) async {
    try {
      final activeWorkout = await _getActiveWorkout(userId);
      return activeWorkout != null;
    } catch (e) {
      throw WorkoutException('Ошибка при проверке активной тренировки: $e');
    }
  }

  /// Удалить тренировку с проверкой
  Future<void> deleteWorkout(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      // Проверяем что это не активная тренировка
      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout != null && workout.completedAt == null) {
        throw WorkoutException(
            'Нельзя удалить активную тренировку. Завершите её сначала.');
      }

      await _workoutRepository.deleteWorkout(workoutId);
    } catch (e) {
      throw WorkoutException('Ошибка при удалении тренировки: $e');
    }
  }

  /// Добавить заметку к тренировке
  Future<void> addNoteToWorkout(int workoutId, String note) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      if (note.isEmpty) {
        throw WorkoutException('Заметка не может быть пустой');
      }

      if (note.length > 1000) {
        throw WorkoutException('Заметка не может быть длиннее 1000 символов');
      }

      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        throw WorkoutException('Тренировка не найдена');
      }

      final updatedWorkout = WorkoutModel(
        workoutId: workout.workoutId,
        userId: workout.userId,
        date: workout.date,
        duration: workout.duration,
        avgHeartRate: workout.avgHeartRate,
        notes: note.trim(),
        volume: workout.volume,
        intensityAvg: workout.intensityAvg,
        fatigueAvg: workout.fatigueAvg,
        completedAt: workout.completedAt,
        createdAt: workout.createdAt,
      );

      await _workoutRepository.updateWorkout(updatedWorkout);
    } catch (e) {
      throw WorkoutException('Ошибка при добавлении заметки: $e');
    }
  }

  /// Получить статистику тренировок
  Future<WorkoutStatistics> getWorkoutStatistics(int userId) async {
    try {
      final workouts = await getUserWorkouts(userId);

      // Фильтруем завершенные тренировки
      final completedWorkouts =
          workouts.where((w) => w.completedAt != null).toList();

      if (completedWorkouts.isEmpty) {
        return WorkoutStatistics.empty();
      }

      // Вычисляем статистику
      final totalWorkouts = completedWorkouts.length;
      final totalDuration = completedWorkouts
          .fold<int>(0, (sum, w) => sum + (w.duration.toInt()));
      final totalVolume =
          completedWorkouts.fold<double>(0, (sum, w) => sum + (w.volume));
      final avgIntensity = totalWorkouts > 0
          ? completedWorkouts
              .fold<double>(0, (sum, w) => sum + (w.intensityAvg)) /
              totalWorkouts
          : 0.0;

      // Вычисляем прогресс (последнюю неделю vs все время)
      final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
      final thisWeekWorkouts = completedWorkouts
          .where((w) => w.date.isAfter(oneWeekAgo))
          .length;

      return WorkoutStatistics(
        totalWorkouts: totalWorkouts,
        totalDuration: totalDuration,
        totalVolume: totalVolume,
        avgIntensity: avgIntensity,
        thisWeekWorkouts: thisWeekWorkouts,
        lastWorkoutDate: completedWorkouts.first.date,
      );
    } catch (e) {
      throw WorkoutException('Ошибка при получении статистики: $e');
    }
  }

  /// Получить активную тренировку (приватный метод)
  Future<WorkoutModel?> _getActiveWorkout(int userId) async {
    final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
    // Активная тренировка - та у которой нет completedAt
    return workouts
        .cast<WorkoutModel?>()
        .firstWhere((w) => w != null && w.completedAt == null, orElse: () => null);
  }

  /// Вычислить метрики тренировки
  Future<WorkoutMetrics> _calculateWorkoutMetrics(int workoutId) async {
    final exercises = await _workoutRepository.getExercisesInWorkout(workoutId);

    if (exercises.isEmpty) {
      return WorkoutMetrics.empty();
    }

    // Бизнес-логика: вычисляем объём (вес x повторы)
    double totalVolume = 0;
    double totalIntensity = 0;
    double totalFatigue = 0;

    for (final exercise in exercises) {
      final sets = await _workoutRepository.getSetsForExercise(exercise.workoutExerciseId);
      
      for (final set in sets) {
        totalVolume += ((set.weight) * (set.reps)).toDouble();
        // SetModel не имеет полей intensity и fatigue, используем defaults
        // totalIntensity += set.intensity ?? 0;
        // totalFatigue += set.fatigue ?? 0;
      }
    }

    final avgIntensity = exercises.isNotEmpty
        ? totalIntensity / exercises.length
        : 0;
    final avgFatigue = exercises.isNotEmpty
        ? totalFatigue / exercises.length
        : 0;

    // Примерная продолжительность = 30 минут на упражнение
    final estimatedDuration = exercises.length * 30;

    return WorkoutMetrics(
      duration: estimatedDuration,
      avgHeartRate: 130, // Примерное значение
      totalVolume: totalVolume.toDouble(),
      avgIntensity: avgIntensity.toDouble(),
      avgFatigue: avgFatigue.toDouble(),
    );
  }
}

/// Метрики тренировки (вычисленные значения)
class WorkoutMetrics {
  final int duration; // в минутах
  final int avgHeartRate;
  final double totalVolume; // в кг x повторы
  final double avgIntensity; // от 1 до 10
  final double avgFatigue; // от 1 до 10

  WorkoutMetrics({
    required this.duration,
    required this.avgHeartRate,
    required this.totalVolume,
    required this.avgIntensity,
    required this.avgFatigue,
  });

  factory WorkoutMetrics.empty() {
    return WorkoutMetrics(
      duration: 0,
      avgHeartRate: 0,
      totalVolume: 0,
      avgIntensity: 0,
      avgFatigue: 0,
    );
  }
}

/// Статистика тренировок пользователя
class WorkoutStatistics {
  final int totalWorkouts;
  final int totalDuration; // в минутах
  final double totalVolume; // в кг x повторы
  final double avgIntensity;
  final int thisWeekWorkouts;
  final DateTime? lastWorkoutDate;

  WorkoutStatistics({
    required this.totalWorkouts,
    required this.totalDuration,
    required this.totalVolume,
    required this.avgIntensity,
    required this.thisWeekWorkouts,
    required this.lastWorkoutDate,
  });

  factory WorkoutStatistics.empty() {
    return WorkoutStatistics(
      totalWorkouts: 0,
      totalDuration: 0,
      totalVolume: 0,
      avgIntensity: 0,
      thisWeekWorkouts: 0,
      lastWorkoutDate: null,
    );
  }

  /// Среднее время на тренировку в минутах
  int get avgDurationPerWorkout => 
      totalWorkouts > 0 ? totalDuration ~/ totalWorkouts : 0;

  /// Динамика: новые тренировки на неделю
  bool get isIncreasingActivity => thisWeekWorkouts > (totalWorkouts ~/ 4);
}

/// Кастомное исключение для ошибок тренировок
class WorkoutException implements Exception {
  final String message;

  WorkoutException(this.message);

  @override
  String toString() => message;
}
