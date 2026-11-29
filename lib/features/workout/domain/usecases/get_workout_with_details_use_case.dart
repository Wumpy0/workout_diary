import 'dart:developer' as developer;

import '../entities/workout_entity.dart';
import '../entities/workout_exercise_entity.dart';
import 'workout_exception.dart';
import '../repositories/set_repository.dart';
import '../repositories/workout_exercise_repository.dart';
import '../repositories/workout_repository.dart';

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

      final workoutExercises =
          await _workoutExerciseRepository.getExercisesInWorkout(workoutId);

      final exercisesWithSets = <WorkoutExerciseEntity>[];
      for (final workoutExercise in workoutExercises) {
        final sets = await _setRepository.getSetsForExercise(
          workoutExercise.workoutExerciseId,
        );
        exercisesWithSets.add(workoutExercise.copyWith(sets: sets));
      }

      return workout.copyWith(workoutExercises: exercisesWithSets);
    } catch (e, stackTrace) {
      developer.log(
        '❌ Ошибка при загрузке тренировки с деталями: $e',
        error: e,
        stackTrace: stackTrace,
      );
      throw WorkoutException('Ошибка при загрузке деталей тренировки: $e');
    }
  }
}
