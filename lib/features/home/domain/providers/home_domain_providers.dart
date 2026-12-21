import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../workout/data/providers/workout_data_providers.dart';
import '../services/strength_index_calculator.dart';
import '../usecases/home_use_cases.dart';

final strengthIndexCalculatorProvider =
    Provider<StrengthIndexCalculator>((ref) {
  return StrengthIndexCalculator();
});

final watchStrengthIndexUseCaseProvider =
    Provider<WatchStrengthIndexUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  final calculator = ref.watch(strengthIndexCalculatorProvider);
  return WatchStrengthIndexUseCase(
    workoutRepository: workoutRepo,
    calculator: calculator,
  );
});

final watchWorkoutActivityUseCaseProvider =
    Provider<WatchWorkoutActivityUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WatchWorkoutActivityUseCase(workoutRepository: workoutRepo);
});

final watchWorkoutVolumeUseCaseProvider =
    Provider<WatchWorkoutVolumeUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WatchWorkoutVolumeUseCase(workoutRepository: workoutRepo);
});

final watchWorkoutIntensityUseCaseProvider =
    Provider<WatchWorkoutIntensityUseCase>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WatchWorkoutIntensityUseCase(workoutRepository: workoutRepo);
});
