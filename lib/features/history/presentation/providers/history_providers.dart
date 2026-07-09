import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../workout/domain/entities/workout_entity.dart';
import '../../domain/providers/history_domain_providers.dart';
import '../../../profile/domain/providers/profile_domain_providers.dart';

/// Provider для выбранного месяца в истории
/// По умолчанию текущий месяц
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Provider для загрузки тренировок за выбранный месяц
/// Группирует тренировки по датам
final workoutsByMonthProvider =
    FutureProvider<Map<DateTime, List<WorkoutEntity>>>((ref) async {
  final getCurrentUserUseCase = ref.watch(getCurrentUserUseCaseProvider);
  final userId = (await getCurrentUserUseCase())?.userId;
  final selectedMonth = ref.watch(selectedMonthProvider);
  final getCompletedWorkoutsUseCase =
      ref.watch(getCompletedWorkoutsUseCaseProvider);

  if (userId == null) {
    print('📅 Provider: no user logged in, returning empty map');
    return {};
  }

  print('📅 Provider: loading workouts for user=$userId, month=$selectedMonth');

  // Получаем дату начала месяца (00:00:00)
  final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
  // Получаем дату КОНЦА месяца (23:59:59) - это ВАЖНО!
  // DateTime(year, month+1, 0) это начало последнего дня (00:00)
  // Нужно добавить почти целый день (86399 секунд = 23:59:59)
  final lastDay = DateTime(selectedMonth.year, selectedMonth.month + 1, 0)
      .add(const Duration(hours: 23, minutes: 59, seconds: 59));

  print('📅 Provider: date range: $firstDay to $lastDay');

  // Загружаем тренировки за месяц
  final workouts = await getCompletedWorkoutsUseCase(
    userId: userId,
    startDate: firstDay,
    endDate: lastDay,
  );

  print('📅 Provider: got ${workouts.length} workouts from repo');

  // Группируем по датам
  final Map<DateTime, List<WorkoutEntity>> grouped = {};

  for (final workout in workouts) {
    final dateKey = DateTime(
        workout.createdAt.year, workout.createdAt.month, workout.createdAt.day);
    print(
        '📅 Provider: grouping workout id=${workout.workoutId} to date=$dateKey');
    if (grouped[dateKey] == null) {
      grouped[dateKey] = [];
    }
    grouped[dateKey]!.add(workout);
  }

  print('📅 Provider: grouped into ${grouped.length} date groups');

  // Сортируем даты в обратном порядке (новые сверху)
  final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

  final result = Map.fromIterable(
    sortedKeys,
    key: (k) => k as DateTime,
    value: (k) => grouped[k] as List<WorkoutEntity>,
  );

  print('📅 Provider: returning ${result.length} date groups');
  return result;
});

/// Provider для форматирования даты в строку
final dateFormatterProvider = Provider<DateFormat>((ref) {
  return DateFormat('d MMMM', 'ru_RU');
});

/// Provider для форматирования месяца в аппбаре
final monthFormatterProvider = Provider<DateFormat>((ref) {
  return DateFormat('MMMM yyyy', 'ru_RU');
});
