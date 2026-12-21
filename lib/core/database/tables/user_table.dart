import 'package:drift/drift.dart';

/// Таблица пользователя
/// 
/// Содержит профильные данные пользователя.
@DataClassName('UserData')
class Users extends Table {
  /// Постоянный ключ единственной записи профиля.
  IntColumn get singleton => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {singleton};

  @override
  List<String> get customConstraints => ['CHECK (singleton = 1)'];

  /// Имя пользователя
  TextColumn get name => text()();

  /// Дата рождения
  DateTimeColumn get birthDate => dateTime().nullable()();

  /// Пол (M/F)
  TextColumn get gender => text().nullable()();

  /// Рост в сантиметрах
  RealColumn get height => real().nullable()();

  /// Вес тела в килограммах
  RealColumn get weight => real().nullable()();

  /// Дата создания аккаунта
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Дата последнего обновления
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
