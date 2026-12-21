import 'workout_exercise_entity.dart';

/// Сущность тренировки
class WorkoutEntity {
  final int? workoutId;
  final double volume;
  final DateTime createdAt;
  final DateTime? completedAt;

  /// null означает, что упражнения ещё не загружены.
  final List<WorkoutExerciseEntity>? workoutExercises;

  WorkoutEntity({
    this.workoutId,
    required this.createdAt,
    this.completedAt,
    double? volume,
    List<WorkoutExerciseEntity>? workoutExercises = const [],
  })  : workoutExercises = workoutExercises == null
            ? null
            : List.unmodifiable(workoutExercises),
        volume = volume ??
            workoutExercises?.fold<double>(
                0, (total, item) => total + item.volume) ??
            0;

  int get duration {
    final end = completedAt;
    if (end == null || end.isBefore(createdAt)) {
      return 0;
    }

    // SQLite хранит обе даты с точностью до секунды
    final startSeconds = createdAt.millisecondsSinceEpoch ~/ 1000;
    final endSeconds = end.millisecondsSinceEpoch ~/ 1000;
    return (endSeconds - startSeconds) ~/ Duration.secondsPerMinute;
  }

  WorkoutEntity copyWith({
    int? workoutId,
    DateTime? createdAt,
    DateTime? completedAt,
    List<WorkoutExerciseEntity>? workoutExercises,
  }) {
    return WorkoutEntity(
      workoutId: workoutId ?? this.workoutId,
      volume: workoutExercises == null ? volume : null,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      workoutExercises: workoutExercises ?? this.workoutExercises,
    );
  }

  @override
  String toString() =>
      'WorkoutEntity(id: $workoutId, duration: $duration min, exercises: ${workoutExercises?.length ?? 0})';
}
