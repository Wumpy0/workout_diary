import 'dart:developer' as developer;
import '../entities/workout_entity.dart';
import '../entities/workout_exercise_entity.dart';
import '../repositories/workout_repository.dart';
import '../repositories/workout_exercise_repository.dart';
import '../repositories/set_repository.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';

class WorkoutUseCases {
  final WorkoutRepository _workoutRepository;
  final WorkoutExerciseRepository _workoutExerciseRepository;
  final SetRepository _setRepository;
  final ExerciseRepository _exerciseRepository;

  WorkoutUseCases({
    required WorkoutRepository workoutRepository,
    required WorkoutExerciseRepository workoutExerciseRepository,
    required SetRepository setRepository,
    required ExerciseRepository exerciseRepository,
  })
      : _workoutRepository = workoutRepository,
        _workoutExerciseRepository = workoutExerciseRepository,
        _setRepository = setRepository,
        _exerciseRepository = exerciseRepository;

  Future<WorkoutEntity?> getWorkoutById(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      return await _workoutRepository.getWorkoutById(workoutId);
    } catch (e) {
      throw WorkoutException('Ошибка при загрузке тренировки: $e');
    }
  }

  Future<WorkoutEntity?> getWorkoutWithDetails(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      // 1. Получить саму тренировку
      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        return null;
      }

      // 2. Получить ID упражнений в тренировке
      final workoutExercises = 
          await _workoutExerciseRepository.getExercisesInWorkout(workoutId);

      // 3. Для каждого упражнения загрузить Exercise данные + Sets
      for (final workoutExercise in workoutExercises) {

        // Получить все подходы для этого упражнения
        final sets = await _setRepository.getSetsForExercise(workoutExercise.workoutExerciseId);
        
        workoutExercise.copyWith(sets: sets);
      }

      // Возвращаем исходный WorkoutEntity с заполненным опциональным полем workoutExercises
      return workout.copyWith(workoutExercises: workoutExercises);
    } catch (e, stackTrace) {
      developer.log(
        '❌ Ошибка при загрузке тренировки с деталями: $e',
        error: e,
        stackTrace: stackTrace,
      );
      throw WorkoutException('Ошибка при загрузке деталей тренировки: $e');
    }
  }

  Future<int> startNewWorkout(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final activeWorkout = await _getActiveWorkout(userId);
      if (activeWorkout != null) {
        throw WorkoutException('У вас уже есть активная тренировка');
      }

      final workoutId = await _workoutRepository.createWorkout(
        userId: userId,
      );

      return workoutId;
    } catch (e) {
      throw WorkoutException('Ошибка при начале тренировки: $e');
    }
  }

  Future<void> completeWorkout(int workoutId) async {
    developer.log('🏋️ Начинаем завершение тренировки ID: $workoutId');
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      developer.log('📋 Получаем данные тренировки...');
      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        throw WorkoutException('Тренировка не найдена');
      }
      developer.log('✅ Тренировка найдена: ${workout.workoutId}');

      developer.log('🏋️ Получаем упражнения...');
      final exercises = await _workoutExerciseRepository.getExercisesInWorkout(workoutId);
      if (exercises.isEmpty) {
        throw WorkoutException('Тренировка должна содержать минимум одно упражнение');
      }
      developer.log('✅ Найдено упражнений: ${exercises.length}');

      developer.log('📊 Рассчитываем метрики...');
      final metrics = await _calculateWorkoutMetrics(workoutId);
      developer.log('✅ Метрики рассчитаны: volume=${metrics.totalVolume}, intensity=${metrics.avgIntensity}');

      // Завершаем тренировку, устанавливая completedAt
      final now = DateTime.now();
      
      developer.log('🔧 Сохраняем тренировку...');
      final completedWorkout = WorkoutEntity(
        workoutId: workout.workoutId,
        userId: workout.userId,
        duration: workout.duration,
        notes: workout.notes,
        volume: metrics.totalVolume,
        intensityAvg: metrics.avgIntensity,
        fatigueAvg: metrics.avgFatigue,
        completedAt: now,
        createdAt: workout.createdAt,
      );
      developer.log('✅ Объект составлен: $completedWorkout');

      developer.log('💾 Сохраняем тренировку в БД...');
      developer.log('   - workoutId: ${completedWorkout.workoutId}');
      developer.log('   - completedAt: ${completedWorkout.completedAt}');
      developer.log('   - volume: ${completedWorkout.volume}');
      await _workoutRepository.updateWorkout(completedWorkout);
      
      // Проверяем что сохранилось в БД
      developer.log('🔍 Проверяем что сохранилось в БД...');
      final saved = await _workoutRepository.getWorkoutById(completedWorkout.workoutId);
      if (saved != null) {
        developer.log('✅ Workout from DB: duration=${saved.duration} мин, completedAt=${saved.completedAt}');
      }
      
      developer.log('✅ ✅ ✅ Тренировка успешно завершена!');
    } catch (e, stackTrace) {
      developer.log('❌ ОШИБКА при завершении тренировки: $e', error: e, stackTrace: stackTrace);
      throw WorkoutException('Ошибка при завершении тренировки: $e');
    }
  }

  Future<WorkoutEntity?> getActiveWorkout(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      return await _getActiveWorkout(userId);
    } catch (e) {
      throw WorkoutException('Ошибка при получении активной тренировки: $e');
    }
  }

  Future<List<WorkoutEntity>> getUserWorkouts(int userId) async {
    try {
      if (userId <= 0) {
        throw WorkoutException('ID пользователя должен быть положительным');
      }

      final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
      workouts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return workouts;
    } catch (e) {
      throw WorkoutException('Ошибка при загрузке тренировок: $e');
    }
  }

  Stream<List<WorkoutEntity>> watchUserWorkouts(int userId) {
    return _workoutRepository.watchWorkoutsByUserId(userId).map((workouts) {
      workouts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return workouts;
    });
  }

  Future<bool> hasActiveWorkout(int userId) async {
    try {
      final activeWorkout = await _getActiveWorkout(userId);
      return activeWorkout != null;
    } catch (e) {
      throw WorkoutException('Ошибка при проверке активной тренировки: $e');
    }
  }

  Future<void> deleteWorkout(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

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

      final updatedWorkout = WorkoutEntity(
        workoutId: workout.workoutId,
        userId: workout.userId,
        duration: workout.duration,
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

  Future<WorkoutStatistics> getWorkoutStatistics(int userId) async {
    try {
      final workouts = await getUserWorkouts(userId);

      final completedWorkouts =
          workouts.where((w) => w.completedAt != null).toList();

      if (completedWorkouts.isEmpty) {
        return WorkoutStatistics.empty();
      }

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

      final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
      final thisWeekWorkouts = completedWorkouts
          .where((w) => w.createdAt.isAfter(oneWeekAgo))
          .length;

      return WorkoutStatistics(
        totalWorkouts: totalWorkouts,
        totalDuration: totalDuration,
        totalVolume: totalVolume,
        avgIntensity: avgIntensity,
        thisWeekWorkouts: thisWeekWorkouts,
        lastWorkoutDate: completedWorkouts.first.createdAt,
      );
    } catch (e) {
      throw WorkoutException('Ошибка при получении статистики: $e');
    }
  }

  Future<WorkoutEntity?> _getActiveWorkout(int userId) async {
    final workouts = await _workoutRepository.getWorkoutsByUserId(userId);
    return workouts
        .cast<WorkoutEntity?>()
        .firstWhere((w) => w != null && w.completedAt == null, orElse: () => null);
  }

  Future<WorkoutMetrics> _calculateWorkoutMetrics(int workoutId) async {
    final exercises = await _workoutExerciseRepository.getExercisesInWorkout(workoutId);

    if (exercises.isEmpty) {
      return WorkoutMetrics.empty();
    }

    // ✅ Просто суммируем уже вычисленные значения из БД (триггеры их пересчитали)
    // Вместо N+1 запросов и пересчётов в коде
    double totalVolume = 0;
    double totalIntensity = 0;
    double totalFatigue = 0;

    for (final exercise in exercises) {
      totalVolume += exercise.volume;
      totalIntensity += exercise.intensityAvg;
      totalFatigue += exercise.fatigueAvg;
    }

    final avgIntensity = exercises.isNotEmpty
        ? totalIntensity / exercises.length
        : 0;
    final avgFatigue = exercises.isNotEmpty
        ? totalFatigue / exercises.length
        : 0;

    final estimatedDuration = exercises.length * 30;

    return WorkoutMetrics(
      duration: estimatedDuration,
      totalVolume: totalVolume.toDouble(),
      avgIntensity: avgIntensity.toDouble(),
      avgFatigue: avgFatigue.toDouble(),
    );
  }
}

class WorkoutMetrics {
  final int duration;
  final double totalVolume;
  final double avgIntensity;
  final double avgFatigue;

  WorkoutMetrics({
    required this.duration,
    required this.totalVolume,
    required this.avgIntensity,
    required this.avgFatigue,
  });

  factory WorkoutMetrics.empty() {
    return WorkoutMetrics(
      duration: 0,
      totalVolume: 0,
      avgIntensity: 0,
      avgFatigue: 0,
    );
  }
}

class WorkoutStatistics {
  final int totalWorkouts;
  final int totalDuration;
  final double totalVolume;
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

  int get avgDurationPerWorkout => 
      totalWorkouts > 0 ? totalDuration ~/ totalWorkouts : 0;

  bool get isIncreasingActivity => thisWeekWorkouts > (totalWorkouts ~/ 4);
}

class WorkoutException implements Exception {
  final String message;

  WorkoutException(this.message);

  @override
  String toString() => message;
}
