import '../../../../core/database/app_database.dart';
import '../models/user_model.dart';

/// Репозиторий для работы с пользователями
class UserRepository {
  final AppDatabase _database;

  UserRepository({required AppDatabase database}) : _database = database;

  Future<UserModel?> getUserById(int userId) async {
    final userData = await _database.getUserById(userId);
    return userData != null ? _userDataToModel(userData) : null;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final userData = await _database.getUserByEmail(email);
    return userData != null ? _userDataToModel(userData) : null;
  }

  Stream<List<UserModel>> watchAllUsers() =>
    _database.watchAllUsers().map(
      (users) => users.map(_userDataToModel).toList(),
    );

  Future<int> createUser({
    required String name,
    required String email,
    String? passwordHash,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) =>
    _database.createUser(
      name: name,
      email: email,
      passwordHash: passwordHash,
      birthDate: birthDate,
      gender: gender,
      height: height,
    );

  Future<bool> updateUser(UserModel user) =>
    _database.updateUser(
      _modelToUserData(user),
    );

  Future<int> deleteUser(int userId) =>
    _database.deleteUser(userId);

  UserModel _userDataToModel(UserData userData) => UserModel(
    userId: userData.userId,
    name: userData.name,
    email: userData.email,
    birthDate: userData.birthDate,
    gender: userData.gender,
    height: userData.height,
    createdAt: userData.createdAt,
  );

  UserData _modelToUserData(UserModel user) => UserData(
    userId: user.userId,
    name: user.name,
    email: user.email,
    passwordHash: '',
    birthDate: user.birthDate,
    gender: user.gender,
    height: user.height,
    createdAt: user.createdAt,
    updatedAt: DateTime.now(),
  );
}
