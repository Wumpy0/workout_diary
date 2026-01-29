import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_providers.dart';
import '../../data/models/exercise_model.dart';
import '../../data/repositories/exercise_repository.dart';
import '../../domain/usecases/exercise_usecases.dart';

/// Provider для репозитория упражнений
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return ExerciseRepository(database: database);
});

/// Provider для Use Cases упражнений
final exerciseUseCasesProvider = Provider<ExerciseUseCases>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return ExerciseUseCases(exerciseRepository: exerciseRepo);
});

/// Stream всех упражнений (реактивно обновляется при изменении БД)
final exercisesStreamProvider = StreamProvider<List<ExerciseModel>>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return exerciseRepo.watchAllExercises();
});

/// Future загрузка упражнения по ID (с кэшированием)
final getExerciseByIdProvider = FutureProvider
    .autoDispose
    .family<ExerciseModel?, int>((ref, exerciseId) async {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return exerciseRepo.getExerciseById(exerciseId);
});
