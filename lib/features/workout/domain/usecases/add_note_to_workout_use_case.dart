import '../entities/workout_entity.dart';
import 'workout_exception.dart';
import '../repositories/workout_repository.dart';

class AddNoteToWorkoutUseCase {
  final WorkoutRepository _workoutRepository;

  AddNoteToWorkoutUseCase({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  Future<void> call(int workoutId, String note) async {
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
}
