import '../../../exercises/data/models/exercise_model.dart';

/// Модель данных для упражнения внутри тренировки
/// 
/// Связывает упражнение с конкретной тренировкой и содержит статистику.
class WorkoutExerciseModel {
  final int workoutExerciseId;
  final int workoutId;
  final int exerciseId;
  final double volume;
  final double intensityAvg;
  final double fatigueAvg;
  final String notes;
  final DateTime createdAt;

  // Дополнительные поля (не из БД, но полезные)
  final ExerciseModel? exercise; // При загрузке с JOIN'ом

  const WorkoutExerciseModel({
    required this.workoutExerciseId,
    required this.workoutId,
    required this.exerciseId,
    this.volume = 0,
    this.intensityAvg = 0,
    this.fatigueAvg = 0,
    this.notes = '',
    required this.createdAt,
    this.exercise,
  });

  /// Конвертировать в JSON
  Map<String, dynamic> toJson() => {
    'workout_exercise_id': workoutExerciseId,
    'workout_id': workoutId,
    'exercise_id': exerciseId,
    'volume': volume,
    'intensity_avg': intensityAvg,
    'fatigue_avg': fatigueAvg,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'exercise': exercise?.toJson(),
  };

  /// Из JSON
  factory WorkoutExerciseModel.fromJson(Map<String, dynamic> json) =>
    WorkoutExerciseModel(
      workoutExerciseId: json['workout_exercise_id'] as int,
      workoutId: json['workout_id'] as int,
      exerciseId: json['exercise_id'] as int,
      volume: json['volume'] as double? ?? 0,
      intensityAvg: json['intensity_avg'] as double? ?? 0,
      fatigueAvg: json['fatigue_avg'] as double? ?? 0,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      exercise: json['exercise'] != null
        ? ExerciseModel.fromJson(json['exercise'] as Map<String, dynamic>)
        : null,
    );

  /// Копировать с изменениями
  WorkoutExerciseModel copyWith({
    int? workoutExerciseId,
    int? workoutId,
    int? exerciseId,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
    String? notes,
    DateTime? createdAt,
    ExerciseModel? exercise,
  }) =>
    WorkoutExerciseModel(
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      volume: volume ?? this.volume,
      intensityAvg: intensityAvg ?? this.intensityAvg,
      fatigueAvg: fatigueAvg ?? this.fatigueAvg,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      exercise: exercise ?? this.exercise,
    );

  @override
  String toString() =>
    'WorkoutExerciseModel(id: $workoutExerciseId, workout: $workoutId, exercise: $exerciseId)';
}
