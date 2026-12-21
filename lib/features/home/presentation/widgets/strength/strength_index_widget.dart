import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/strength_point_entity.dart';
import '../../providers/home_providers.dart';
import 'strength_chart.dart';

class StrengthIndexWidget extends ConsumerWidget {
  static const _visiblePointCount = 8;
  const StrengthIndexWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(strengthIndexProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
      child: state.when(
        loading: () => _buildContent(context, const [], loading: true),
        error: (_, __) => SizedBox(
            height: 180,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Не удалось загрузить индекс силы'),
                TextButton(
                    onPressed: () => ref.invalidate(strengthIndexProvider),
                    child: const Text('Повторить')),
              ],
            )),
        data: (points) => _buildContent(
            context,
            points.length > _visiblePointCount
                ? points.sublist(points.length - _visiblePointCount)
                : points),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<StrengthPointEntity> points,
      {bool loading = false}) {
    final colors = context.themeColors;
    final latest = points.reversed.where((point) => point.hasScore).firstOrNull;
    final stale = latest != null && latest != points.last;
    final change = latest?.change?.round();
    final delta = change == null
        ? '—'
        : change > 0
            ? '+$change п.'
            : change < 0
                ? '−${-change} п.'
                : '0 п.';
    final deltaColor = change == null || change == 0
        ? colors.textSecondaryColor
        : change > 0
            ? colors.successColor
            : colors.errorColor;
    final caption = stale
        ? 'Последняя оценка · ${DateFormat('dd.MM.yyyy').format(latest.date.toLocal())}'
        : 'Индекс';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(3, 0, 3, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(caption,
                        style: TextStyle(
                            color: colors.textPrimaryColor,
                            fontWeight: AppConstants.fontWeightSemiBold,
                            fontSize: stale
                                ? AppConstants.fontSize13
                                : AppConstants.fontSizeBase)),
                    const SizedBox(height: 3),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(latest?.index?.round().toString() ?? '—',
                            style: TextStyle(
                                color: colors.textPrimaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 29,
                                height: 1))),
                  ])),
              if (latest != null) ...[
                const SizedBox(width: AppConstants.paddingSmall),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                      Text(delta,
                          style: TextStyle(
                              color: deltaColor,
                              fontSize: AppConstants.fontSize13,
                              fontWeight: AppConstants.fontWeightSemiBold)),
                      const SizedBox(height: AppConstants.paddingXSmall),
                      Text('к прошлым результатам',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                              color: colors.activityLabelColor,
                              fontSize: AppConstants.fontSize11)),
                    ])),
              ],
            ],
          )),
      StrengthChart(points: points),
      if (!loading && latest == null)
        Text(
            points.isEmpty
                ? 'Завершите первую тренировку, чтобы начать отслеживать прогресс.'
                : 'Пока нет оценки. Для первого индекса выполните одно упражнение с отягощением на 1–10 повторений в четырёх тренировках.',
            style: TextStyle(
                color: colors.textSecondaryColor,
                fontSize: AppConstants.fontSize13)),
    ]);
  }
}
