import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../history/presentation/pages/workout_history_screen.dart';
import '../../../domain/entities/workout_activity_entity.dart';
import '../../providers/home_providers.dart';
import 'activity_calendar.dart';
import 'workout_streak_badge.dart';

class WorkoutActivityWidget extends ConsumerWidget {
  const WorkoutActivityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.themeColors;
    final activity = ref.watch(workoutActivityProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Активность',
                    style: TextStyle(
                        color: colors.textPrimaryColor,
                        fontSize: AppConstants.fontSizeBase,
                        fontWeight: AppConstants.fontWeightSemiBold)),
                const SizedBox(height: 5),
                Text('Последние ${WorkoutActivityEntity.weekCount} недель',
                    style: TextStyle(
                        color: colors.textSecondaryColor,
                        fontSize: AppConstants.fontSize13)),
              ])),
          const SizedBox(width: AppConstants.paddingSmall),
          SizedBox(
              width: 46,
              height: 53,
              child: activity.hasValue
                  ? WorkoutStreakBadge(weeks: activity.requireValue.streakWeeks)
                  : null),
        ]),
        const SizedBox(height: 18),
        activity.when(
          data: (data) => ActivityCalendar(activity: data),
          loading: () => ExcludeSemantics(
              child: IgnorePointer(
                  child: Opacity(
                      opacity: AppConstants.opacityDisabled,
                      child: ActivityCalendar(
                          activity: WorkoutActivityEntity.fromDates(
                              const [], DateTime.now()))))),
          error: (_, __) => Center(
              child: Column(children: [
            const Text('Не удалось загрузить активность'),
            TextButton(
                onPressed: () => ref.invalidate(workoutActivityProvider),
                child: const Text('Повторить')),
          ])),
        ),
        if (!activity.hasError) ...[
          const SizedBox(height: AppConstants.paddingMedium),
          Row(children: [
            Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                    color: colors.activityActiveColor,
                    borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: AppConstants.padding6),
            Text('День тренировки',
                style: TextStyle(
                    color: colors.activityLabelColor,
                    fontSize: AppConstants.fontSize11)),
          ]),
        ],
        const SizedBox(height: AppConstants.paddingMedium),
        Material(
            color: colors.activityButtonColor,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              highlightColor: colors.activityPressedColor,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const WorkoutHistoryScreen())),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.paddingMedium,
                          vertical: AppConstants.paddingSmall),
                      child: Row(children: [
                        Expanded(
                            child: Text('История тренировок',
                                style: TextStyle(
                                    fontSize: AppConstants.fontSize13,
                                    fontWeight: AppConstants.fontWeightSemiBold,
                                    color: colors.textPrimaryColor))),
                        Icon(Icons.chevron_right,
                            size: AppConstants.iconSizeSmall,
                            color: colors.textPrimaryColor),
                      ]))),
            )),
      ]),
    );
  }
}
