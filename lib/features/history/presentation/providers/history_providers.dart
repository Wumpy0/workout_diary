import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../workout/domain/entities/workout_entity.dart';
import '../../domain/providers/history_domain_providers.dart';

final workoutDaysProvider =
    StreamProvider.autoDispose.family<Set<DateTime>, DateTime>((ref, monday) {
  final watchDays = ref.watch(watchWorkoutDaysUseCaseProvider);
  return watchDays(monday);
});

final dayWorkoutsProvider = StreamProvider.autoDispose
    .family<List<WorkoutEntity>, DateTime>((ref, day) {
  final watchSessions = ref.watch(watchDayWorkoutsUseCaseProvider);
  return watchSessions(day);
});
