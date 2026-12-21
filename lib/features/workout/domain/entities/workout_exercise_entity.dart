import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../sets/domain/entities/set_entity.dart';

/// Упражнение в тренировке. Данные каталога доступны при загрузке истории.
class WorkoutExerciseEntity {
  final int? workoutExerciseId;
  final int? workoutId;
  final int exerciseId;
  final ExerciseEntity? exercise;
  final double volume;
  final String? notes;

  /// Все подходы этого упражнения в тренировке (опционально)
  final List<SetEntity>? sets;

  WorkoutExerciseEntity({
    this.workoutExerciseId,
    this.workoutId,
    required this.exerciseId,
    this.exercise,
    this.notes,
    double? volume,
    List<SetEntity>? sets = const [],
  })  : assert(exercise == null || exercise.exerciseId == exerciseId),
        sets = sets == null ? null : List.unmodifiable(sets),
        volume = volume ??
            sets?.fold<double>(0, (total, item) => total + item.volume) ??
            0;

  /// Максимальный вес в упражнении
  double get maxWeight {
    final s = sets ?? [];
    if (s.isEmpty) return 0;
    return s.map((e) => e.weight).reduce((a, b) => a > b ? a : b);
  }

  /// Количество подходов
  int get setsCount => sets?.length ?? 0;

  WorkoutExerciseEntity copyWith({
    int? workoutExerciseId,
    int? workoutId,
    int? exerciseId,
    String? notes,
    List<SetEntity>? sets,
  }) {
    return WorkoutExerciseEntity(
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      exercise:
          exerciseId == null || exerciseId == this.exerciseId ? exercise : null,
      volume: sets == null ? volume : null,
      notes: notes ?? this.notes,
      sets: sets ?? this.sets,
    );
  }

  @override
  String toString() =>
      'WorkoutExerciseEntity(id: $workoutExerciseId, exercise: $exerciseId, sets: ${sets?.length ?? 0}, volume: $volume)';
}
