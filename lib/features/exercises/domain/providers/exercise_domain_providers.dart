import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../usecases/exercise_usecases.dart';
import '../../data/providers/exercise_data_providers.dart';

/// Provider для Use Cases упражнений (Domain слой)
/// Зависит от репозитория из Data слоя
final exerciseUseCasesProvider = Provider<ExerciseUseCases>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return ExerciseUseCases(exerciseRepository: exerciseRepo);
});
