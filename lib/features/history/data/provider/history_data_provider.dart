import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../../workout/data/repositories/workout_repository_impl.dart';
import '../../../workout/domain/repositories/workout_repository.dart';

/// Provider для репозитория тренировок (переиспользуем из workout)
final historyWorkoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutRepositoryImpl(database: database);
});