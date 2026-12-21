import 'package:drift/drift.dart';
import 'workout_table.dart';
import 'exercise_table.dart';

/// Таблица упражнений в тренировке
///
/// Связывает конкретное упражнение с конкретной тренировкой.
/// В одной тренировке может быть много упражнений.
@DataClassName('WorkoutExerciseData')
class WorkoutExercises extends Table {
  /// Уникальный идентификатор
  IntColumn get workoutExerciseId => integer().autoIncrement()();

  /// ID тренировки (внешний ключ)
  IntColumn get workoutId => integer().references(Workouts, #workoutId)();

  /// ID упражнения (внешний ключ)
  IntColumn get exerciseId => integer().references(Exercises, #exerciseId)();

  /// Общий объём упражнения (в кг)
  RealColumn get volume => real().withDefault(const Constant(0))();

  /// Лучший 1ПМ для 1–10 повторений в этой записи упражнения
  RealColumn get bestEstimated1RM =>
      real().named('best_estimated_1rm').nullable()();

  /// Максимум пяти предыдущих выполнений без текущей тренировки
  RealColumn get reference1RM => real().named('reference_1rm').nullable()();

  /// Средняя интенсивность в процентах, может превышать 100
  RealColumn get intensityAvg => real().withDefault(const Constant(0))();

  /// Порядковый номер
  IntColumn get order => integer().withDefault(const Constant(0))();
}
