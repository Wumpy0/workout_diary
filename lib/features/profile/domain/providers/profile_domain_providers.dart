import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/profile_data_providers.dart';
import '../usecases/user_use_cases.dart';

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return GetCurrentUserUseCase(userRepo);
});

final getUserByIdUseCaseProvider = Provider<GetUserByIdUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return GetUserByIdUseCase(userRepo);
});

final watchCurrentUserUseCaseProvider = Provider<WatchCurrentUserUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return WatchCurrentUserUseCase(userRepo);
});

final createUserProfileUseCaseProvider = Provider<CreateUserProfileUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return CreateUserProfileUseCase(userRepo);
});

final updateUserProfileUseCaseProvider = Provider<UpdateUserProfileUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UpdateUserProfileUseCase(userRepo);
});

final updateUserFieldUseCaseProvider = Provider<UpdateUserFieldUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UpdateUserFieldUseCase(userRepo);
});

final deleteUserProfileUseCaseProvider = Provider<DeleteUserProfileUseCase>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return DeleteUserProfileUseCase(userRepo);
});

final userIdProvider = FutureProvider<int>((ref) async {
  final getCurrentUserUseCase = ref.watch(getCurrentUserUseCaseProvider);
  final user = await getCurrentUserUseCase();
  return user?.userId ?? -1;
});