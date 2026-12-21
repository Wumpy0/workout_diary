import 'package:drift/drift.dart';
import 'workout_exercise_table.dart';

/// Таблица подходов (сетов)
///
/// Один подход = один сет = одна строка.
/// Содержит вес, повторения, время отдыха и т.д.
@DataClassName('SetData')
class Sets extends Table {
  /// Уникальный идентификатор
  IntColumn get setId => integer().autoIncrement()();

  /// ID упражнения в тренировке (внешний ключ)
  IntColumn get workoutExerciseId =>
      integer().references(WorkoutExercises, #workoutExerciseId)();

  /// Вес в килограммах
  RealColumn get weight => real().withDefault(const Constant(0))();

  /// Количество повторений
  IntColumn get reps => integer().withDefault(const Constant(0))();

  /// Объём подхода (вес * повторения), вычисляется SQLite
  RealColumn get volume =>
      real().generatedAs(weight * reps.cast<double>(), stored: true)();

  /// Для одного повторения максимум равен поднятому весу.
  RealColumn get estimated1RM => real().named('estimated_1rm').generatedAs(
        const CustomExpression<double>(
          'CASE WHEN weight <= 0 OR reps <= 0 THEN 0.0 '
          'WHEN reps = 1 THEN weight ELSE weight * (1.0 + reps / 30.0) END',
        ),
        stored: true,
      )();

  /// Процент от опорного 1ПМ. Ноль означает отсутствие оценки.
  RealColumn get intensity => real().withDefault(const Constant(0))();

  /// Время отдыха после этого подхода (в секундах)
  IntColumn get restTime => integer().withDefault(const Constant(60))();

  /// Примечание (RIR - reps in reserve, самочувствие и т.д.)
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Порядковый номер
  IntColumn get order => integer().withDefault(const Constant(0))();
}
