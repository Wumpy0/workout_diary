import 'workout_exercise_entity.dart';

/// Сущность тренировки
class WorkoutEntity {
  final int workoutId;
  final int userId;
  final int duration;
  final String notes;
  final double volume;
  final double intensityAvg;
  final double fatigueAvg;
  final DateTime createdAt;
  final DateTime? completedAt;

  /// Необязательное поле — список упражнений в тренировке.
  /// Можно не заполнять для лёгких операций (оптимизация).
  final List<WorkoutExerciseEntity>? workoutExercises;

  const WorkoutEntity({
    required this.workoutId,
    required this.userId,
    required this.duration,
    this.notes = '',
    required this.volume,
    required this.intensityAvg,
    required this.fatigueAvg,
    required this.createdAt,
    this.completedAt,
    this.workoutExercises,
  });

  WorkoutEntity copyWith({
    int? workoutId,
    int? userId,
    int? duration,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
    List<WorkoutExerciseEntity>? workoutExercises,
  }) =>
    WorkoutEntity(
      workoutId: workoutId ?? this.workoutId,
      userId: userId ?? this.userId,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      volume: volume,
      intensityAvg: intensityAvg,
      fatigueAvg: fatigueAvg,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      workoutExercises: workoutExercises ?? this.workoutExercises,
    );

  @override
  String toString() =>
      'WorkoutEntity(id: $workoutId, user: $userId, duration: $duration min, exercises: ${workoutExercises?.length ?? 0})';
}
