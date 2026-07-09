import 'dart:developer' as developer;

import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';
import '../repositories/workout_exercise_repository.dart';

class CompleteWorkoutUseCase {
  final WorkoutRepository _workoutRepository;
  final WorkoutExerciseRepository _workoutExerciseRepository;

  CompleteWorkoutUseCase({
    required WorkoutRepository workoutRepository,
    required WorkoutExerciseRepository workoutExerciseRepository,
  })  : _workoutRepository = workoutRepository,
        _workoutExerciseRepository = workoutExerciseRepository;

  Future<void> call(int workoutId) async {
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

      final now = DateTime.now();

      developer.log('🔧 Сохраняем тренировку...');
      final completedWorkout = WorkoutEntity(
        workoutId: workout.workoutId,
        userId: workout.userId,
        duration: workout.duration,
        notes: workout.notes,
        volume: 0,
        intensityAvg: 0,
        fatigueAvg: 0,
        completedAt: now,
        createdAt: workout.createdAt,
      );
      developer.log('✅ Объект составлен: $completedWorkout');

      developer.log('💾 Сохраняем тренировку в БД...');
      developer.log('   - workoutId: ${completedWorkout.workoutId}');
      developer.log('   - completedAt: ${completedWorkout.completedAt}');
      developer.log('   - volume: ${completedWorkout.volume}');
      await _workoutRepository.updateWorkout(completedWorkout);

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
}
