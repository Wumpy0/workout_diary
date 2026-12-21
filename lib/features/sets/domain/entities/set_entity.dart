/// Сущность подхода (сета)
///
/// Представляет один подход упражнения (например: 5 повторений × 80 кг).
class SetEntity {
  final int? setId;
  final int? workoutExerciseId;
  final double weight;
  final int reps;
  final double volume;
  final int restTime;
  final String notes;

  const SetEntity({
    this.setId,
    this.workoutExerciseId,
    required this.weight,
    required this.reps,
    this.restTime = 60,
    this.notes = '',
    double? volume,
  }) : volume = volume ?? weight * reps;

  /// Копировать с изменениями
  SetEntity copyWith({
    int? setId,
    int? workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
  }) {
    final newWeight = weight ?? this.weight;
    final newReps = reps ?? this.reps;
    return SetEntity(
      setId: setId ?? this.setId,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      weight: newWeight,
      reps: newReps,
      volume: newWeight == this.weight && newReps == this.reps ? volume : null,
      restTime: restTime ?? this.restTime,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() =>
      'SetEntity(id: $setId, exercise: $workoutExerciseId, weight: ${weight}kg, reps: $reps, volume: $volume)';
}
