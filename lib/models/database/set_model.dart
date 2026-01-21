/// Модель данных для подхода (сета)
/// 
/// Представляет один подход упражнения (например: 5 повторений × 80 кг).
class SetModel {
  final int setId;
  final int workoutExerciseId;
  final double weight;
  final int reps;
  final int restTime;
  final String notes;
  final DateTime createdAt;

  const SetModel({
    required this.setId,
    required this.workoutExerciseId,
    required this.weight,
    required this.reps,
    this.restTime = 60,
    this.notes = '',
    required this.createdAt,
  });

  /// Конвертировать в JSON
  Map<String, dynamic> toJson() => {
    'set_id': setId,
    'workout_exercise_id': workoutExerciseId,
    'weight': weight,
    'reps': reps,
    'rest_time': restTime,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
  };

  /// Из JSON
  factory SetModel.fromJson(Map<String, dynamic> json) => SetModel(
    setId: json['set_id'] as int,
    workoutExerciseId: json['workout_exercise_id'] as int,
    weight: json['weight'] as double? ?? 0,
    reps: json['reps'] as int? ?? 0,
    restTime: json['rest_time'] as int? ?? 60,
    notes: json['notes'] as String? ?? '',
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  /// Копировать с изменениями
  SetModel copyWith({
    int? setId,
    int? workoutExerciseId,
    double? weight,
    int? reps,
    int? restTime,
    String? notes,
    DateTime? createdAt,
  }) =>
    SetModel(
      setId: setId ?? this.setId,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      restTime: restTime ?? this.restTime,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );

  /// Текстовое представление подхода
  String getDisplayText() => '$reps × ${weight.toStringAsFixed(1)} кг';

  @override
  String toString() => 'SetModel(id: $setId, reps: $reps, weight: $weight)';
}
