import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/features/home/domain/services/strength_index_calculator.dart';
import 'package:workout_app/features/workout/domain/entities/workout_strength_input.dart';

WorkoutStrengthInput row(int workout, double? result, {int exercise = 1}) {
  return (
    workoutId: workout,
    createdAt: DateTime(2026, 1, workout),
    exerciseId: exercise,
    bestEstimated1RM: result,
  );
}

void main() {
  final calculator = StrengthIndexCalculator();
  test('Пустая история и отсутствие подходящего максимума', () {
    expect(calculator.calculate([]), isEmpty);
    final points = calculator.calculate([
      row(1, null),
      row(2, 0),
      row(3, double.infinity),
      row(4, 110),
      row(5, 120),
      row(6, 120),
      row(7, 130),
    ]);
    expect(points.take(6).every((p) => !p.hasScore), isTrue);
    expect(points.last.index, closeTo(390 / 350 * 100, 1e-8));
    expect(points.last.change, closeTo(30 / 350 * 100, 1e-8));
  });

  test('Пропуски не изменяют базу и предыдущий результат', () {
    final points = calculator.calculate([
      row(1, 85),
      row(2, 90),
      row(3, 95),
      row(4, 94.5),
      row(5, 0),
      row(90, 92.7),
    ]);
    expect(points[2].index, isNull);
    expect(points[3].index, closeTo(105, 1e-8));
    expect(points[3].change, closeTo(-0.5 / 90 * 100, 1e-8));
    expect(points[4].change, isNull);
    expect(points.last.index, closeTo(103, 1e-8));
    expect(points.last.change, closeTo(-2, 1e-8));
  });
  test('Разные базы, новый вид и сплит', () {
    final rows = [
      for (int i = 1; i <= 3; i++) ...[row(i, 100), row(i, 50, exercise: 2)],
      row(4, 105),
      row(4, 49.5, exercise: 2),
      row(4, 150, exercise: 3),
      row(5, 60, exercise: 2),
      row(6, 104),
    ];
    final points = calculator.calculate(rows);
    expect(points[3].index, closeTo(102, 1e-8));
    expect(points[3].change, closeTo(2, 1e-8));
    expect(points[3].exerciseCount, 2);
    expect(points.last.index, closeTo(104, 1e-8));
    expect(points.last.change, closeTo(-1, 1e-8));
    expect(calculator.calculate(rows).first.hasScore, isFalse);
  });
}
