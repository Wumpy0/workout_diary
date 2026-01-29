/// Сущность тренировки (Domain layer)
class WorkoutEntity {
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

  const WorkoutEntity({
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

  @override
  String toString() => 'WorkoutEntity(id: $workoutId, user: $userId, duration: $duration min)';
}
