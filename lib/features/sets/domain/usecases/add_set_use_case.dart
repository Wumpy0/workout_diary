import '../repositories/set_repository.dart';
import 'set_exception.dart';
import 'set_validator.dart';

class AddSetUseCase {
  final SetRepository _setRepository;
  final SetValidator _validator;

  AddSetUseCase({
    required SetRepository setRepository,
    SetValidator? validator,
  })  : _setRepository = setRepository,
        _validator = validator ?? SetValidator();

  Future<int> call({
    required int workoutExerciseId,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) async {
    if (workoutExerciseId <= 0) {
      throw SetValidationException(
          'ID упражнения в тренировке должен быть положительным');
    }
    _validator.validateSetInput(weight: weight, reps: reps, restTime: restTime);

    try {
      return await _setRepository.addSetToExercise(
        workoutExerciseId: workoutExerciseId,
        weight: weight,
        reps: reps,
        restTime: restTime,
        notes: notes.trim(),
      );
    } on SetException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
          SetException('Ошибка при добавлении подхода: $error'), stackTrace);
    }
  }
}
