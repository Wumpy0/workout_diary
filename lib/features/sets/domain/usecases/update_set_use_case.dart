import '../entities/set_entity.dart';
import '../repositories/set_repository.dart';
import 'set_exception.dart';
import 'set_validator.dart';

class UpdateSetUseCase {
  final SetRepository _setRepository;
  final SetValidator _validator;

  UpdateSetUseCase({
    required SetRepository setRepository,
    SetValidator? validator,
  })  : _setRepository = setRepository,
        _validator = validator ?? SetValidator();

  Future<void> call({
    required SetEntity set,
    required double weight,
    required int reps,
    required int restTime,
    required String notes,
  }) async {
    if (set.setId <= 0 || set.workoutExerciseId <= 0) {
      throw SetValidationException(
          'ID подхода и упражнения должны быть положительными');
    }
    _validator.validateSetInput(weight: weight, reps: reps, restTime: restTime);

    try {
      final updated = set.copyWith(
          weight: weight,
          reps: reps,
          restTime: restTime,
          notes: notes.trim(),
          volume: weight * reps);
      if (!await _setRepository.updateSet(updated)) {
        throw SetNotFoundException();
      }
    } on SetException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
          SetException('Ошибка при обновлении подхода: $error'), stackTrace);
    }
  }
}
