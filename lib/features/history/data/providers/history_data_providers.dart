import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../../workout/data/providers/workout_data_providers.dart';
import '../../domain/repositories/history_repository.dart';
import '../repositories/history_repository_impl.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final workouts = ref.watch(workoutRepositoryProvider);
  return HistoryRepositoryImpl(database: db, workoutRepository: workouts);
});
