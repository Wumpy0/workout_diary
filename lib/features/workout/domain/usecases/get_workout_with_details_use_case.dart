import 'dart:developer' as developer;

import '../../../sets/domain/repositories/set_repository.dart';
import '../entities/workout_entity.dart';
import '../entities/workout_exercise_entity.dart';
import '../repositories/workout_exercise_repository.dart';
import '../repositories/workout_repository.dart';
import 'workout_exception.dart';

class GetWorkoutWithDetailsUseCase {
  final WorkoutRepository _workoutRepository;
  final WorkoutExerciseRepository _workoutExerciseRepository;
  final SetRepository _setRepository;

  GetWorkoutWithDetailsUseCase({
    required WorkoutRepository workoutRepository,
    required WorkoutExerciseRepository workoutExerciseRepository,
    required SetRepository setRepository,
  })  : _workoutRepository = workoutRepository,
        _workoutExerciseRepository = workoutExerciseRepository,
        _setRepository = setRepository;

  Future<WorkoutEntity?> call(int workoutId) async {
    try {
      if (workoutId <= 0) {
        throw WorkoutException('ID тренировки должен быть положительным');
      }

      final workout = await _workoutRepository.getWorkoutById(workoutId);
      if (workout == null) {
        return null;
      }

      return await loadDetails(workout);
    } on WorkoutException {
      rethrow;
    } catch (e, stackTrace) {
      developer.log('Ошибка загрузки тренировки',
          error: e, stackTrace: stackTrace);
      throw WorkoutException('Ошибка при загрузке деталей тренировки: $e');
    }
  }

  Future<WorkoutEntity> loadDetails(WorkoutEntity workout) async {
    try {
      final id = workout.workoutId;
      if (id == null) throw WorkoutException('Тренировка ещё не сохранена');
      final workoutExercises =
          await _workoutExerciseRepository.getExercisesInWorkout(id);

      final exercisesWithSets = <WorkoutExerciseEntity>[];
      for (final workoutExercise in workoutExercises) {
        final entryId = workoutExercise.workoutExerciseId;
        if (entryId == null) {
          throw WorkoutException('Упражнение ещё не сохранено');
        }
        final sets = await _setRepository.getSetsForExercise(entryId);
        exercisesWithSets.add(workoutExercise.copyWith(sets: sets));
      }

      return workout.copyWith(workoutExercises: exercisesWithSets);
    } on WorkoutException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
          WorkoutException('Ошибка при загрузке упражнений и подходов: $error'),
          stackTrace);
    }
  }
}
