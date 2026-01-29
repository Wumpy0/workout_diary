/// Модель данных Workout для использования в приложении
/// 
/// Представляет одну тренировку пользователя.
class WorkoutModel {
  final int workoutId;
  final int userId;
  final DateTime date;
  final int duration;
  final int? avgHeartRate;
  final String notes;
  final double volume;
  final double intensityAvg;
  final double fatigueAvg;
  final DateTime createdAt;
  final DateTime? completedAt;

  const WorkoutModel({
    required this.workoutId,
    required this.userId,
    required this.date,
    required this.duration,
    this.avgHeartRate,
    this.notes = '',
    this.volume = 0,
    this.intensityAvg = 0,
    this.fatigueAvg = 0,
    required this.createdAt,
    this.completedAt,
  });

  /// Конвертировать в JSON
  Map<String, dynamic> toJson() => {
    'workout_id': workoutId,
    'user_id': userId,
    'date': date.toIso8601String(),
    'duration': duration,
    'avg_heart_rate': avgHeartRate,
    'notes': notes,
    'volume': volume,
    'intensity_avg': intensityAvg,
    'fatigue_avg': fatigueAvg,
    'created_at': createdAt.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
  };

  /// Из JSON
  factory WorkoutModel.fromJson(Map<String, dynamic> json) => WorkoutModel(
    workoutId: json['workout_id'] as int,
    userId: json['user_id'] as int,
    date: DateTime.parse(json['date'] as String),
    duration: json['duration'] as int,
    avgHeartRate: json['avg_heart_rate'] as int?,
    notes: json['notes'] as String? ?? '',
    volume: json['volume'] as double? ?? 0,
    intensityAvg: json['intensity_avg'] as double? ?? 0,
    fatigueAvg: json['fatigue_avg'] as double? ?? 0,
    createdAt: DateTime.parse(json['created_at'] as String),
    completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
  );

  /// Копировать с изменениями
  WorkoutModel copyWith({
    int? workoutId,
    int? userId,
    DateTime? date,
    int? duration,
    int? avgHeartRate,
    String? notes,
    double? volume,
    double? intensityAvg,
    double? fatigueAvg,
    DateTime? createdAt,
    DateTime? completedAt,
  }) =>
    WorkoutModel(
      workoutId: workoutId ?? this.workoutId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      duration: duration ?? this.duration,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      notes: notes ?? this.notes,
      volume: volume ?? this.volume,
      intensityAvg: intensityAvg ?? this.intensityAvg,
      fatigueAvg: fatigueAvg ?? this.fatigueAvg,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );

  @override
  String toString() => 'WorkoutModel(id: $workoutId, user: $userId, duration: $duration min)';
}
