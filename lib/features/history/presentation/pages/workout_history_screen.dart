import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page_bar.dart';
import '../providers/history_providers.dart';
import '../widgets/history_week_calendar.dart';
import '../widgets/history_workout_section.dart';
import 'edit_workout_screen.dart';

class WorkoutHistoryScreen extends ConsumerStatefulWidget {
  const WorkoutHistoryScreen({super.key});
  @override
  ConsumerState<WorkoutHistoryScreen> createState() {
    return _WorkoutHistoryScreenState();
  }
}

class _WorkoutHistoryScreenState extends ConsumerState<WorkoutHistoryScreen> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  void _select(DateTime day) {
    setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final monday = DateTime(_day.year, _day.month, _day.day - _day.weekday + 1);
    final days = ref.watch(workoutDaysProvider(monday));
    final sessions = ref.watch(dayWorkoutsProvider(_day));
    final month = DateFormat('LLLL yyyy', 'ru_RU').format(_day);
    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppPageBar(
        title: 'История',
        subtitle: month[0].toUpperCase() + month.substring(1),
        trailing: TextButton(
          style: TextButton.styleFrom(
              backgroundColor: colors.activityButtonColor,
              foregroundColor: colors.accentColor,
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.borderRadiusMedium))),
          onPressed: () => _select(DateUtils.dateOnly(DateTime.now())),
          child: const Text('Сегодня'),
        ),
      ),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(children: [
          HistoryWeekCalendar(
              day: _day,
              trained: days.asData?.value ?? const {},
              onSelect: _select),
          if (days.hasError)
            TextButton(
                onPressed: () => ref.invalidate(workoutDaysProvider(monday)),
                child: const Text('Повторить загрузку календаря')),
          Expanded(
              child: sessions.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, stack) => Center(
                child: TextButton(
                    onPressed: () => ref.invalidate(dayWorkoutsProvider(_day)),
                    child:
                        const Text('Не удалось загрузить историю. Повторить'))),
            data: (workouts) {
              if (workouts.isEmpty) {
                return Center(
                    child: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 44, color: colors.accentColor),
                  const SizedBox(height: AppConstants.paddingLarge),
                  Text('В этот день тренировок нет',
                      style: TextStyle(color: colors.activityLabelColor)),
                ])));
              }
              return ListView(
                  key: ValueKey(_day),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  children: [
                    for (final (index, workout) in workouts.indexed)
                      HistoryWorkoutSection(
                          key: ValueKey(workout.workoutId),
                          workout: workout,
                          index: index,
                          multiple: workouts.length > 1,
                          onEdit: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EditWorkoutScreen(original: workout)))),
                  ]);
            },
          )),
        ]),
      ))),
    );
  }
}
