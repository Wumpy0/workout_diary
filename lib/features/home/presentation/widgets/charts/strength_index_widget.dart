import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../providers/home_providers.dart';
import 'workout_chart.dart';
import 'workout_chart_header.dart';

class StrengthIndexWidget extends ConsumerWidget {
  const StrengthIndexWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(strengthIndexProvider);
    if (state.hasError) {
      return SizedBox(
          height: 180,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Не удалось загрузить индекс силы'),
              TextButton(
                  onPressed: () => ref.invalidate(strengthIndexProvider),
                  child: const Text('Повторить')),
            ],
          ));
    }
    final points = state.valueOrNull ?? const [];
    final visible = points.length > visibleWorkoutCount
        ? points.sublist(points.length - visibleWorkoutCount)
        : points;
    final latest =
        visible.reversed.where((point) => point.hasScore).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        WorkoutChartHeader(
          metric: ChartMetric.strength,
          value: latest?.index,
          difference: latest?.change,
          lastEstimateDate:
              latest != null && latest != visible.last ? latest.date : null,
        ),
        WorkoutChart(
          metric: ChartMetric.strength,
          points: [
            for (final point in visible) (date: point.date, value: point.index)
          ],
        ),
        if (!state.isLoading && latest == null)
          Text(
            visible.isEmpty
                ? 'Завершите первую тренировку, чтобы начать отслеживать прогресс.'
                : 'Пока нет оценки. Для первого индекса выполните одно упражнение с отягощением на 1–10 повторений в четырёх тренировках.',
            style: TextStyle(
                color: context.themeColors.textSecondaryColor,
                fontSize: AppConstants.fontSize13),
          ),
      ]),
    );
  }
}
