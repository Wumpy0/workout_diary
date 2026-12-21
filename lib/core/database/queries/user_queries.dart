part of '../app_database.dart';

extension UserQueries on AppDatabase {
  Future<UserData?> getCurrentUser() => select(users).getSingleOrNull();

  /// Создать нового пользователя
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
  }) =>
      into(users).insert(
        UsersCompanion(
          name: Value(name),
          birthDate: Value(birthDate),
          gender: Value(gender),
          height: Value(height),
          weight: Value(weight),
        ),
      );

  /// Обновить пользователя
  /// Обновляет только изменяемые поля. createdAt не меняется.
  Future<bool> updateUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
    double? weight,
  }) async {
    final rowsAffected = await update(users).write(
      UsersCompanion(
        name: Value(name),
        birthDate: Value(birthDate),
        gender: Value(gender),
        height: Value(height),
        weight: Value(weight),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }
}
