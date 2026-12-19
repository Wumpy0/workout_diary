import '../../../sets/domain/usecases/set_validator.dart';
import '../repositories/workout_repository.dart';

import 'workout_exception.dart';

class AddExerciseWithFirstSetUseCase {
  final WorkoutRepository _workoutRepository;
  final SetValidator _validator;

  AddExerciseWithFirstSetUseCase({
    required WorkoutRepository workoutRepository,
    SetValidator? validator,
  })  : _workoutRepository = workoutRepository,
        _validator = validator ?? SetValidator();

  Future<int> call({
    required int? workoutId,
    required int exerciseId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) async {
    if (workoutId != null && workoutId <= 0) {
      throw WorkoutException('ID тренировки должен быть положительным');
    }
    if (exerciseId <= 0) {
      throw WorkoutException('ID упражнения должен быть положительным');
    }
    _validator.validateSetInput(weight: weight, reps: reps, restTime: restTime);

    try {
      return await _workoutRepository.addExerciseWithFirstSet(
        workoutId: workoutId,
        exerciseId: exerciseId,
        weight: weight,
        reps: reps,
        restTime: restTime,
        notes: notes.trim(),
      );
    } on WorkoutException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
          WorkoutException(
              'Ошибка при добавлении упражнения с первым подходом: $error'),
          stackTrace);
    }
  }
}
