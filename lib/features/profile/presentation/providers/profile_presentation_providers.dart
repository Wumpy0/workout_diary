import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/providers/profile_domain_providers.dart';

/// Текущий пользователь
final currentUserProvider = FutureProvider<UserEntity?>((ref) async {
  final userUseCases = ref.watch(userUseCasesProvider);
  return userUseCases.getCurrentUser();
});
