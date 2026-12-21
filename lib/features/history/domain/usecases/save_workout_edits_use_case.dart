import '../../../sets/domain/usecases/set_validator.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../entities/workout_details.dart';
import '../repositories/history_repository.dart';
import 'history_exception.dart';

class SaveWorkoutEditsUseCase {
  final HistoryRepository _repository;
  SaveWorkoutEditsUseCase({required HistoryRepository repository})
      : _repository = repository;

  Future<void> call(WorkoutEntity original, WorkoutEntity edited) async {
    if (original.workoutId == null ||
        original.completedAt == null ||
        original.workoutId != edited.workoutId ||
        original.createdAt != edited.createdAt ||
        original.completedAt != edited.completedAt) {
      throw HistoryException('Нельзя изменить дату или номер тренировки');
    }
    if (original.matches(edited)) return;
    final validator = SetValidator();
    for (final entry in edited.entries) {
      if (entry.workoutId != null && entry.workoutId != original.workoutId) {
        throw HistoryException('Упражнение не принадлежит тренировке');
      }
      if (entry.loadedSets.isEmpty) throw HistoryException('Добавьте подход');
      for (final set in entry.loadedSets) {
        if (set.workoutExerciseId != null &&
            set.workoutExerciseId != entry.workoutExerciseId) {
          throw HistoryException('Подход не принадлежит упражнению');
        }
        validator.validateSetInput(
            weight: set.weight, reps: set.reps, restTime: set.restTime);
      }
    }
    try {
      await _repository.save(original, edited);
    } on HistoryException {
      rethrow;
    } catch (error, stack) {
      Error.throwWithStackTrace(
          HistoryException('Не удалось сохранить тренировку'), stack);
    }
  }
}
