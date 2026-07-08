import '../../../exercises/domain/entities/exercise_entity.dart';
import 'set_entity.dart';

/// Сущность упражнения в тренировке со всеми подходами
/// 
/// Содержит полную информацию об упражнении и все его подходы в этой тренировке.
/// Это composite объект, который объединяет:
/// - Информацию об упражнении (название, мышечная группа, тип)
/// - Все подходы (сеты) этого упражнения в конкретной тренировке
/// - ID упражнения в тренировке (для операций с БД)
class WorkoutExerciseEntity {
  final int workoutExerciseId;
  final int workoutId;
  final int exerciseId;
  final double volume;
  final double intensityAvg;
  final double fatigueAvg;
  final String? notes;
  final DateTime createdAt;

  /// Все подходы этого упражнения в тренировке (опционально)
  final List<SetEntity>? sets;

  const WorkoutExerciseEntity({
    required this.workoutExerciseId,
    required this.workoutId,
    required this.exerciseId,
    required this.volume,
    required this.intensityAvg,
    required this.fatigueAvg,
    this.notes,
    required this.createdAt,
    required this.sets,
  });

  /// Максимальный вес в упражнении
  double get maxWeight {
    final s = sets ?? [];
    if (s.isEmpty) return 0;
    return s.map((e) => e.weight).reduce((a, b) => a > b ? a : b);
  }

  /// Количество подходов
  int get setsCount => sets?.length ?? 0;

  /// Копировать с изменениями
  WorkoutExerciseEntity copyWith({
    int? workoutExerciseId,
    int? workoutId,
    int? exerciseId,
    String? notes,
    DateTime? createdAt,
    List<SetEntity>? sets,
  }) =>
      WorkoutExerciseEntity(
        workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
        workoutId: workoutId ?? this.workoutId,
        exerciseId: exerciseId ?? this.exerciseId,
        volume: volume,
        intensityAvg: intensityAvg,
        fatigueAvg: fatigueAvg,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        sets: sets ?? this.sets,
      );

  @override
  String toString() =>
      'WorkoutExerciseEntity(id: $workoutExerciseId, exercise: $exerciseId, sets: ${sets?.length ?? 0}, volume: $volume, intensity: $intensityAvg, fatigue: $fatigueAvg)';
}