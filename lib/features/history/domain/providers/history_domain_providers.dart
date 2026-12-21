import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../workout/data/providers/workout_data_providers.dart';
import '../../data/providers/history_data_providers.dart';
import '../usecases/history_use_cases.dart';

final watchWorkoutDaysUseCaseProvider =
    Provider<WatchWorkoutDaysUseCase>((ref) {
  final repo = ref.watch(historyRepositoryProvider);
  return WatchWorkoutDaysUseCase(repository: repo);
});

final watchDayWorkoutsUseCaseProvider =
    Provider<WatchDayWorkoutsUseCase>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return WatchDayWorkoutsUseCase(repository: repo);
});

final saveWorkoutEditsUseCaseProvider =
    Provider<SaveWorkoutEditsUseCase>((ref) {
  final repo = ref.watch(historyRepositoryProvider);
  return SaveWorkoutEditsUseCase(repository: repo);
});
