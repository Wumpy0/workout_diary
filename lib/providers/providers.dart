import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../models/database/exercise_model.dart';
import '../models/database/user_model.dart';
import '../models/database/workout_model.dart';
import '../repositories/exercise_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/workout_repository.dart';
import '../usecases/exercise_usecases.dart';
import '../usecases/user_usecases.dart';
import '../usecases/workout_usecases.dart';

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
// USER PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Stream всех пользователей (реактивно)
final usersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.watchAllUsers();
});

/// Future для получения текущего пользователя
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.getUserById(userId);
});

/// Future для получения пользователя по email
final getUserByEmailProvider = FutureProvider
    .autoDispose
    .family<UserModel?, String>((ref, email) async {
  final userRepo = ref.watch(userRepositoryProvider);
  return userRepo.getUserByEmail(email);
});

// ═══════════════════════════════════════════════════════════════════════════
// WORKOUT PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Stream всех тренировок пользователя (реактивно)
final userWorkoutsStreamProvider =
    StreamProvider<List<WorkoutModel>>((ref) {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.watchWorkoutsByUserId(userId);
});

/// Future для проверки наличия активной тренировки
final hasOngoingWorkoutProvider = FutureProvider<bool>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.hasOngoingWorkout(userId);
});

/// Future для получения текущей (активной) тренировки
final currentWorkoutProvider = FutureProvider<WorkoutModel?>((ref) async {
  final userId = ref.watch(userIdProvider);
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getCurrentWorkout(userId);
});

/// Future для получения тренировки по ID
final getWorkoutByIdProvider =
    FutureProvider.autoDispose.family<WorkoutModel?, int>((ref, workoutId) async {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getWorkoutById(workoutId);
});

/// Future для получения тренировок за период
final getWorkoutsByDateRangeProvider = FutureProvider.autoDispose
    .family<List<WorkoutModel>, ({int userId, DateTime startDate, DateTime endDate})>(
        (ref, params) async {
  final workoutRepo = ref.watch(workoutRepositoryProvider);
  return workoutRepo.getWorkoutsByDateRange(
    userId: params.userId,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

// ═══════════════════════════════════════════════════════════════════════════
// INITIALIZATION PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════

/// Future для инициализации приложения (загрузка упражнений при первом запуске)
final appInitializationProvider = FutureProvider<bool>((ref) async {
  final exerciseRepo = ref.watch(exerciseRepositoryProvider);
  final prefs = await ref.watch(sharedPreferencesProvider.future);

  final isDbInitialized = prefs.getBool('isDbInitialized') ?? false;

  if (!isDbInitialized) {
    await exerciseRepo.initializeDefaultExercises();
    await prefs.setBool('isDbInitialized', true);
  }

  return true;
});

