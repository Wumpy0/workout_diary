import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../providers/home_providers.dart';
import 'workout_chart.dart';
import 'workout_chart_header.dart';

class WorkoutIntensityWidget extends ConsumerWidget {
  const WorkoutIntensityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workoutIntensityProvider);
    if (state.hasError) {
      return Column(children: [
        const Text('Не удалось загрузить интенсивность'),
        TextButton(
          onPressed: () => ref.invalidate(workoutIntensityProvider),
          child: const Text('Повторить'),
        ),
      ]);
    }
    final points = state.valueOrNull ?? const [];
    final measured = points.reversed.where((point) => point.value != null);
    final latest = measured.firstOrNull;
    final previous = measured.skip(1).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        WorkoutChartHeader(
          metric: ChartMetric.intensity,
          value: latest?.value,
          difference:
              previous == null ? null : latest!.value! - previous.value!,
          lastEstimateDate:
              latest != null && latest != points.last ? latest.date : null,
        ),
        WorkoutChart(metric: ChartMetric.intensity, points: points),
        if (!state.isLoading && points.isNotEmpty && latest == null)
          Text(
            'Для оценки интенсивности повторите в следующей тренировке упражнение, для которого уже рассчитан 1ПМ.',
            style: TextStyle(
                color: context.themeColors.textSecondaryColor,
                fontSize: AppConstants.fontSize13),
          ),
      ]),
    );
  }
}
