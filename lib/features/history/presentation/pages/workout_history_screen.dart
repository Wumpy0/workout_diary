import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/history_providers.dart';
import '../widgets/workout_history_card.dart';
import '../widgets/month_selector.dart';

class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final workoutsByMonthAsync = ref.watch(workoutsByMonthProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'История тренировок',
          style: TextStyle(fontWeight: AppConstants.fontWeightSemiBold),
        ),
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingLarge,
              vertical: AppConstants.paddingMedium,
            ),
            child: Column(
              children: [
                MonthSelector(
                  selectedMonth: selectedMonth,
                  onMonthChanged: (newMonth) {
                    ref.read(selectedMonthProvider.notifier).state = newMonth;
                  },
                ),
                const SizedBox(height: AppConstants.paddingMedium),
              ],
            ),
          ),
        ),
      ),
      body: workoutsByMonthAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: context.themeColors.subtleTextColor,
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              Text('Ошибка: $error'),
            ],
          ),
        ),
        data: (workoutsByDate) {
          if (workoutsByDate.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    decoration: BoxDecoration(
                      color: context.themeColors.accentColor.withOpacity(AppConstants.opacityLight),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      size: AppConstants.iconSizeXLarge,
                      color: context.themeColors.accentColor.withOpacity(AppConstants.opacityDisabled),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingXLarge),
                  Text(
                    'Нет тренировок за этот месяц',
                    style:
                        Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: AppConstants.fontWeightSemiBold,
                        ),
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),
                  Text(
                    'Начните новую тренировку, чтобы заполнить историю',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.themeColors.metadataColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            itemCount: workoutsByDate.length,
            itemBuilder: (context, index) {
              final dateKey = workoutsByDate.keys.elementAt(index);
              final workouts = workoutsByDate[dateKey]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(context, dateKey),
                  const SizedBox(height: AppConstants.paddingMedium),
                  ...workouts.asMap().entries.map((entry) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: entry.key < workouts.length - 1
                            ? AppConstants.paddingMedium
                            : AppConstants.paddingXLarge,
                      ),
                      child: WorkoutHistoryCard(
                        workout: entry.value,
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context, DateTime date) {
    final formatter = DateFormat('EEEE, d MMMM', 'ru_RU');
    final dateString = formatter.format(date).split(',');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: dateString[0],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.themeColors.accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: dateString.length > 1 ? ',${dateString[1]}' : '',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.themeColors.accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
