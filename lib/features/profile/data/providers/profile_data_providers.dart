import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../domain/repositories/user_repository.dart';
import '../repositories/user_repository_impl.dart';

/// Provider для репозитория пользователей
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return UserRepositoryImpl(database: database);
});

final userIdProvider = StateProvider<int>((ref) {
  return 1; // Заглушка, позже можно интегрировать Firebase Auth
});
