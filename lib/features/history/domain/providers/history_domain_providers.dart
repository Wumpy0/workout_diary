import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/provider/history_data_provider.dart';
import '../../domain/usecases/history_usecases.dart';

/// Провайдер для HistoryUseCases
final historyUseCasesProvider = Provider<HistoryUseCases>((ref) {
  final historyWorkoutRepository = ref.watch(historyWorkoutRepositoryProvider);
  return HistoryUseCases(workoutRepository: historyWorkoutRepository);
});