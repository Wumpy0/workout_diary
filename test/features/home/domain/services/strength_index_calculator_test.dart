import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/features/home/domain/services/strength_index_calculator.dart';
import 'package:workout_app/features/workout/domain/entities/workout_strength_input.dart';

WorkoutStrengthInput row(int workout, double weight,
        {int reps = 6, int exercise = 1}) =>
    (
      workoutId: workout,
      createdAt: DateTime(2026, 1, workout),
      exerciseId: exercise,
      weight: weight,
      reps: reps,
    );

void main() {
  final calculator = StrengthIndexCalculator();
  test('Пустая история и границы допустимых повторений', () {
    expect(calculator.calculate([]), isEmpty);
    final points = calculator.calculate([
      row(1, 0),
      row(2, -1),
      row(3, 100, reps: 2),
      row(4, 100, reps: 11),
      row(5, double.infinity),
      row(6, 100, reps: 3),
      row(7, 90, reps: 10),
      row(8, 100),
      row(9, 110, reps: 3),
      row(9, 100, reps: 10),
      row(9, 200, reps: 1),
    ]);
    expect(points.length, 9);
    expect(points.take(8).every((p) => !p.hasScore), isTrue);
    // База (110 + 120 + 120) / 3. Лучший подход 100 × 10.
    expect(points.last.index, closeTo(400 / 350 * 100, 1e-8));
    expect(points.last.change, closeTo(40 / 350 * 100, 1e-8));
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
  test('Разные базы, дубли упражнения, новый вид и сплит', () {
    final rows = [
      for (int i = 1; i <= 3; i++) ...[row(i, 100), row(i, 50, exercise: 2)],
      row(4, 103),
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
