import '../../../workout/domain/entities/workout_strength_input.dart';
import '../entities/strength_point_entity.dart';

class StrengthIndexCalculator {
  /// Вход содержит один максимум на упражнение за тренировку в порядке даты и ID.
  /// При каждом изменении истории заново формируем базы всех упражнений.
  List<StrengthPointEntity> calculate(List<WorkoutStrengthInput> inputs) {
    final progress = <int, _ExerciseProgress>{};
    final points = <StrengthPointEntity>[];
    var i = 0;
    while (i < inputs.length) {
      final workout = inputs[i];
      var count = 0;
      var index = 0.0;
      var change = 0.0;
      while (i < inputs.length && inputs[i].workoutId == workout.workoutId) {
        final row = inputs[i++];
        final id = row.exerciseId;
        final result = row.bestEstimated1RM;
        if (id == null || result == null || !result.isFinite || result <= 0) {
          continue;
        }
        final exercise = progress[id] ??= _ExerciseProgress();
        final score = exercise.record(result);
        if (score == null) continue;
        count++;
        index += (score.index - index) / count;
        change += (score.change - change) / count;
      }
      points.add(StrengthPointEntity(
        workoutId: workout.workoutId,
        date: workout.createdAt,
        index: count == 0 ? null : index,
        change: count == 0 ? null : change,
        exerciseCount: count,
      ));
    }
    return points;
  }
}

class _ExerciseProgress {
  static const _baselineSampleCount = 3;
  static const _baseIndex = 100.0;
  int _samples = 0;
  double _baseline = 0;
  double _previous = 0;

  ({double index, double change})? record(double result) {
    final previous = _previous;
    _previous = result;
    if (_samples < _baselineSampleCount) {
      _samples++;
      _baseline += (result - _baseline) / _samples;
      return null;
    }
    // Первую оценку сравниваем с третьим выполнением, у которого ещё нет точки.
    final index = result / _baseline * _baseIndex;
    final change = (result - previous) / _baseline * _baseIndex;
    if (!index.isFinite || !change.isFinite) return null;
    return (index: index, change: change);
  }
}
