import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/exercise_entity.dart';
import '../../domain/providers/exercise_domain_providers.dart';

/// Stream всех упражнений (реактивно обновляется при изменении БД)
/// Presentation слой: для UI
final exercisesStreamProvider = StreamProvider<List<ExerciseEntity>>((ref) {
  final exerciseUseCases = ref.watch(exerciseUseCasesProvider);
  return exerciseUseCases.watchAllExercisesForUI();
});

/// Future загрузка упражнения по ID (с кэшированием)
/// Presentation слой: для UI
final getExerciseByIdProvider = FutureProvider
    .autoDispose
    .family<ExerciseEntity?, int>((ref, exerciseId) async {
  final exerciseUseCases = ref.watch(exerciseUseCasesProvider);
  return exerciseUseCases.getExerciseById(exerciseId);
});
