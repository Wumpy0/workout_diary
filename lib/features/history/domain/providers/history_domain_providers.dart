import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/provider/history_data_provider.dart';
import '../usecases/history_use_cases.dart';

final getCompletedWorkoutsUseCaseProvider =
    Provider<GetCompletedWorkoutsUseCase>((ref) {
  final historyWorkoutRepository = ref.watch(historyWorkoutRepositoryProvider);
  return GetCompletedWorkoutsUseCase(historyWorkoutRepository);
});

final getWorkoutsByDateRangeUseCaseProvider =
    Provider<GetWorkoutsByDateRangeUseCase>((ref) {
  final historyWorkoutRepository = ref.watch(historyWorkoutRepositoryProvider);
  return GetWorkoutsByDateRangeUseCase(historyWorkoutRepository);
});
