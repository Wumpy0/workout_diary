import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/home_providers.dart';
import 'workout_chart.dart';
import 'workout_chart_header.dart';

class WorkoutVolumeWidget extends ConsumerWidget {
  const WorkoutVolumeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workoutVolumeProvider);
    if (state.hasError) {
      return Column(children: [
        const Text('Не удалось загрузить объём'),
        TextButton(
          onPressed: () => ref.invalidate(workoutVolumeProvider),
          child: const Text('Повторить'),
        ),
      ]);
    }
    final points = state.valueOrNull ?? const [];
    final measured = points.reversed;
    final latest = measured.firstOrNull;
    final previous = measured.skip(1).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        WorkoutChartHeader(
          metric: ChartMetric.volume,
          value: latest?.value,
          difference:
              previous == null ? null : latest!.value! - previous.value!,
        ),
        WorkoutChart(metric: ChartMetric.volume, points: points),
      ]),
    );
  }
}
