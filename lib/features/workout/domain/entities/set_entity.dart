/// Сущность подхода (сета)
/// 
/// Представляет один подход упражнения (например: 5 повторений × 80 кг).
class SetEntity {
  final int setId;
  final int workoutExerciseId;
  final double weight;
  final int reps;
  final double volume;
  final int restTime;
  final String notes;
  final DateTime createdAt;

  const SetEntity({
    required this.setId,
    required this.workoutExerciseId,
    required this.weight,
    required this.reps,
    this.volume = 0,
    this.restTime = 60,
    this.notes = '',
    required this.createdAt,
  });

  /// Копировать с изменениями
  SetEntity copyWith({
    int? setId,
    int? workoutExerciseId,
    double? weight,
    int? reps,
    double? volume,
    int? restTime,
    String? notes,
    DateTime? createdAt,
  }) =>
    SetEntity(
      setId: setId ?? this.setId,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      volume: volume ?? this.volume,
      restTime: restTime ?? this.restTime,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );

  @override
  String toString() =>
    'SetEntity(id: $setId, exercise: $workoutExerciseId, weight: ${weight}kg, reps: $reps, volume: $volume)';
}
