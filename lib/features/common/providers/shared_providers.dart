import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/models/exercise_model.dart';
import '../../profile/data/models/user_model.dart';
import '../../workout/data/models/workout_model.dart';
import '../../exercises/data/repositories/exercise_repository.dart';
import '../../profile/data/repositories/user_repository.dart';
import '../../workout/data/repositories/workout_repository.dart';
import '../../exercises/domain/usecases/exercise_usecases.dart';
import '../../profile/domain/usecases/user_usecases.dart';
import '../../workout/domain/usecases/workout_usecases.dart';

// ═══════════════════════════════════════════════════════════════════════════
// DATABASE & PREFERENCES
// ═══════════════════════════════════════════════════════════════════════════

/// Provider для базы данных
/// Создаётся один раз и переиспользуется везде
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Provider для SharedPreferences
/// Нужен для сохранения флага инициализации БД
final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

// ═══════════════════════════════════════════════════════════════════════════
// REPOSITORY PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Provider для репозитория упражнений
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return ExerciseRepository(database: database);
});

/// Provider для репозитория пользователей
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return UserRepository(database: database);
});

/// Provider для репозитория тренировок
final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutRepository(database: database);
});

// ═══════════════════════════════════════════════════════════════════════════
// STATE PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Provider для ID текущего пользователя
/// По умолчанию используется ID 1 (можно расширить для автентификации)
final userIdProvider = StateProvider<int>((ref) {
  return 1; // Заглушка, позже можно интегрировать Firebase Auth
});

// ═══════════════════════════════════════════════════════════════════════════
// USE CASE PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Provider для Use Cases упражнений
final exerciseUseCasesProvider = Provider<ExerciseUseCases>((ref) {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  return ExerciseUseCases(exerciseRepository: exerciseRepo);
});

/// Provider для Use Cases пользователя
final userUseCasesProvider = Provider<UserUseCases>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return UserUseCases(userRepository: userRepo);
});

/// Provider для Use Cases тренировок
final workoutUseCasesProvider = Provider<WorkoutUseCases>((ref) {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return WorkoutUseCases(workoutRepository: workoutRepo);
});

// ═══════════════════════════════════════════════════════════════════════════
// EXERCISE PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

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

// ═══════════════════════════════════════════════════════════════════════════
// WORKOUT PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Stream тренировок текущего пользователя (реактивно обновляется)
final userWorkoutsStreamProvider = StreamProvider<List<WorkoutModel>>((ref) {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.watchWorkoutsByUserId(userId);
});

/// Текущая активная тренировка (если есть)
final currentWorkoutProvider = FutureProvider<WorkoutModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getCurrentWorkout(userId);
});

/// Future загрузка конкретной тренировки по ID
final getWorkoutByIdProvider = FutureProvider
    .autoDispose
    .family<WorkoutModel?, int>((ref, workoutId) async {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getWorkoutById(workoutId);
});

// ═══════════════════════════════════════════════════════════════════════════
// USER PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Текущий пользователь
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.getUserById(userId);
});

// ═══════════════════════════════════════════════════════════════════════════
// INITIALIZATION & STATE
// ═══════════════════════════════════════════════════════════════════════════

/// Проверка инициализации приложения (БД)
final appInitializationProvider = FutureProvider<void>((ref) async {
  // БД инициализируется при первом обращении через databaseProvider
  ref.watch(databaseProvider);
});

/// Проверка наличия текущей активной тренировки
final hasOngoingWorkoutProvider = FutureProvider<bool>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.hasOngoingWorkout(userId);
});
