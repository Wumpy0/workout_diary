import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/set_data_providers.dart';
import '../usecases/set_use_cases.dart';

final addSetUseCaseProvider = Provider<AddSetUseCase>((ref) {
  final setRepo = ref.watch(setRepositoryProvider);
  return AddSetUseCase(setRepository: setRepo);
});

final updateSetUseCaseProvider = Provider<UpdateSetUseCase>((ref) {
  final setRepo = ref.watch(setRepositoryProvider);
  return UpdateSetUseCase(setRepository: setRepo);
});
