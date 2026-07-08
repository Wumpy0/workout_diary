import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../usecases/user_usecases.dart';
import '../../data/providers/profile_data_providers.dart';

/// Provider для Use Cases пользователя
final userUseCasesProvider = Provider<UserUseCases>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UserUseCases(userRepository: userRepo);
});

final userIdProvider = FutureProvider<int>((ref) async {
  final userUseCases = ref.watch(userUseCasesProvider);
  final user = await userUseCases.getCurrentUser();
  return user?.userId ?? -1; // Возвращаем -1, если пользователь не найден
});