/// Одна завершённая тренировка, включая тренировки без оценки.
class StrengthPointEntity {
  final int workoutId;
  final DateTime date;
  final double? index;
  final double? change;
  final int exerciseCount;

  const StrengthPointEntity({
    required this.workoutId,
    required this.date,
    required this.index,
    required this.change,
    required this.exerciseCount,
  });

  bool get hasScore => index != null;
}
