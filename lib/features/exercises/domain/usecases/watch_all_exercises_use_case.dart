import '../entities/exercise_entity.dart';
import '../repositories/exercise_repository.dart';

class WatchAllExercisesUseCase {
  final ExerciseRepository _exerciseRepository;

  WatchAllExercisesUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Stream<List<ExerciseEntity>> call() {
    return _exerciseRepository.watchAllExercises().map((exercises) {
      exercises.sort((a, b) => a.name.compareTo(b.name));
      return exercises;
    });
  }
}
