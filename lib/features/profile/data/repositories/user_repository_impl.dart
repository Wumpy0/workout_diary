import '../../../../core/database/app_database.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';

/// Репозиторий для работы с пользователями
class UserRepositoryImpl implements UserRepository {
  final AppDatabase _database;

  UserRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final userData = await _database.getCurrentUser();
    return userData != null ? _userDataToEntity(userData) : null;
  }

  @override
  Future<UserEntity?> getUserById(int userId) async {
    final userData = await _database.getUserById(userId);
    return userData != null ? _userDataToEntity(userData) : null;
  }

  @override
  Stream<List<UserEntity>> watchAllUsers() =>
    _database.watchAllUsers().map(
      (users) => users.map(_userDataToEntity).toList(),
    );

  @override
  Future<int> createUser({
    required String name,
    DateTime? birthDate,
    String? gender,
    double? height,
  }) =>
    _database.createUser(
      name: name,
      birthDate: birthDate,
      gender: gender,
      height: height,
    );

  @override
  Future<bool> updateUser(UserEntity user) =>
    _database.updateUser(
      _entityToUserData(user),
    );

  @override
  Future<int> deleteUser(int userId) =>
    _database.deleteUser(userId);

  UserEntity _userDataToEntity(UserData userData) => UserEntity(
    userId: userData.userId,
    name: userData.name,
    birthDate: userData.birthDate,
    gender: userData.gender,
    height: userData.height,
    createdAt: userData.createdAt,
  );

  UserData _entityToUserData(UserEntity user) => UserData(
    userId: user.userId,
    name: user.name,
    birthDate: user.birthDate,
    gender: user.gender,
    height: user.height,
    createdAt: user.createdAt,
    updatedAt: DateTime.now(),
  );
}
