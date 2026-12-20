/// Одна строка истории. У тренировки может не быть упражнений или подходов.
typedef WorkoutStrengthInput = ({
  int workoutId,
  DateTime createdAt,
  int? exerciseId,
  double? weight,
  int? reps,
});
