import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/database_providers.dart';
import '../../../workout/presentation/providers/workout_providers.dart';
import '../../../workout/data/models/workout_model.dart';
import '../../../workout/data/repositories/workout_repository.dart';

/// Provider для выбранного месяца в истории
/// По умолчанию текущий месяц
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Provider для репозитория тренировок (переиспользуем из workout)
final historyWorkoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return WorkoutRepository(database: database);
});

/// Provider для загрузки тренировок за выбранный месяц
/// Группирует тренировки по датам
final workoutsByMonthProvider = FutureProvider<Map<DateTime, List<WorkoutModel>>>((ref) async {
  final userId = ref.watch(userIdProvider);
  final selectedMonth = ref.watch(selectedMonthProvider);
  final workoutRepo = ref.watch(historyWorkoutRepositoryProvider);
  
  // Получаем дату начала и конца месяца
  final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
  final lastDay = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
  
  // Загружаем тренировки за месяц
  final workouts = await workoutRepo.getWorkoutsByDateRange(
    userId: userId,
    startDate: firstDay,
    endDate: lastDay,
  );
  
  // Группируем по датам
  final Map<DateTime, List<WorkoutModel>> grouped = {};
  
  for (final workout in workouts) {
    final dateKey = DateTime(workout.createdAt.year, workout.createdAt.month, workout.createdAt.day);
    if (grouped[dateKey] == null) {
      grouped[dateKey] = [];
    }
    grouped[dateKey]!.add(workout);
  }
  
  // Сортируем даты в обратном порядке (новые сверху)
  final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  
  return Map.fromIterable(
    sortedKeys,
    key: (k) => k as DateTime,
    value: (k) => grouped[k] as List<WorkoutModel>,
  );
});

/// Provider для форматирования даты в строку
final dateFormatterProvider = Provider<DateFormat>((ref) {
  return DateFormat('d MMMM', 'ru_RU');
});

/// Provider для форматирования месяца в аппбаре
final monthFormatterProvider = Provider<DateFormat>((ref) {
  return DateFormat('MMMM yyyy', 'ru_RU');
});
