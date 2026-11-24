import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../workout/data/providers/workout_data_providers.dart';
import '../usecases/history_use_cases.dart';

final getCompletedWorkoutsUseCaseProvider =
    Provider<GetCompletedWorkoutsUseCase>((ref) {
  final historyWorkoutRepository = ref.watch(workoutRepositoryProvider);
  return GetCompletedWorkoutsUseCase(historyWorkoutRepository);
});
