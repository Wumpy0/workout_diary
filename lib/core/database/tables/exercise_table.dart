import 'package:drift/drift.dart';

/// Таблица справочника упражнений
/// 
/// Содержит список доступных упражнений с их параметрами.
/// Можно добавлять новые упражнения, но базовые должны быть предзаполнены.
@DataClassName('ExerciseData')
class Exercises extends Table {
  /// Уникальный идентификатор
  IntColumn get exerciseId => integer().autoIncrement()();

  /// Название упражнения (Жим лёжа, Приседания и т.д.)
  TextColumn get name => text().unique()();

  /// SQLite сохраняет поисковое имя при записи упражнения.
  TextColumn get normalizedName => text().generatedAs(
    FunctionCallExpression<String>('normalize_exercise_name', [name]),
    stored: true,
  )();

  /// Мышечная группа (Грудь, Ноги, Спина и т.д.)
  TextColumn get muscleGroup => text()();

  /// Тип упражнения (Compound - базовое, Isolation - изолирующее и т.д.)
  TextColumn get type => text()();

  /// Описание упражнения
  TextColumn get description => text().withDefault(const Constant(''))();

  /// Дата создания
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

