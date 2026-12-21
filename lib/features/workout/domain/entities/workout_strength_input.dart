/// Лучший результат уникального упражнения в тренировке. У тренировки может не быть упражнений или подходов.
typedef WorkoutStrengthInput = ({
  int workoutId,
  DateTime createdAt,
  int? exerciseId,
  double? bestEstimated1RM,
});
