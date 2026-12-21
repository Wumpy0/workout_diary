import '../../../sets/domain/entities/set_entity.dart';
import '../../../workout/domain/entities/workout_entity.dart';
import '../../../workout/domain/entities/workout_exercise_entity.dart';
import '../usecases/history_exception.dart';

/// В истории пустой список означает удаление, а незагруженный — ошибку.
extension WorkoutDetails on WorkoutEntity {
  List<WorkoutExerciseEntity> get entries =>
      workoutExercises ??
      (throw HistoryException('Упражнения тренировки не загружены'));

  bool matches(WorkoutEntity other) {
    final items = entries;
    final previous = other.entries;
    return workoutId == other.workoutId &&
        createdAt == other.createdAt &&
        completedAt == other.completedAt &&
        notes == other.notes &&
        items.length == previous.length &&
        items.indexed.every((pair) => pair.$2.matches(previous[pair.$1]));
  }
}

extension ExerciseDetails on WorkoutExerciseEntity {
  List<SetEntity> get loadedSets =>
      sets ?? (throw HistoryException('Подходы упражнения не загружены'));

  bool matches(WorkoutExerciseEntity other) {
    final items = loadedSets;
    final previous = other.loadedSets;
    return workoutExerciseId == other.workoutExerciseId &&
        exerciseId == other.exerciseId &&
        notes == other.notes &&
        items.length == previous.length &&
        items.indexed.every((pair) => pair.$2.matches(previous[pair.$1]));
  }
}

extension SetDetails on SetEntity {
  bool matches(SetEntity other) {
    return setId == other.setId &&
        weight == other.weight &&
        reps == other.reps &&
        restTime == other.restTime &&
        notes == other.notes;
  }
}
