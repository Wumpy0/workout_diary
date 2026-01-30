import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../domain/usecases/user_usecases.dart';

/// Provider для репозитория пользователей
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return UserRepository(database: database);
});

/// Provider для Use Cases пользователя
final userUseCasesProvider = Provider<UserUseCases>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UserUseCases(userRepository: userRepo);
});

/// Provider для ID текущего пользователя (реэкспортируем из workout)
/// Он здесь может использоваться для загрузки профиля
final userIdFromWorkoutProvider = FutureProvider<int>((ref) async {
  // Получаем ID из workout providers
  // Это может быть расширено для получения из Firebase Auth
  return 1;
});

/// Текущий пользователь (Stream для реактивного обновления)
final currentUserProvider = StreamProvider
    .autoDispose
    .family<UserModel?, int>((ref, userId) {
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.watchAllUsers().map((users) {
    try {
      return users.firstWhere((u) => u.userId == userId);
    } catch (e) {
      return null;
    }
  });
});
