import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import 'workout_chart.dart';
import 'workout_chart_info.dart';

class WorkoutChartHeader extends StatelessWidget {
  final ChartMetric metric;
  final double? value;
  final double? difference;
  final DateTime? lastEstimateDate;

  const WorkoutChartHeader({
    super.key,
    required this.metric,
    required this.value,
    required this.difference,
    this.lastEstimateDate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final stale = lastEstimateDate != null;
    final difference = this.difference;
    final change = difference == null
        ? null
        : metric == ChartMetric.strength
            ? difference.roundToDouble()
            : (difference * 10).round() / 10;
    final sign = change == null || change == 0
        ? ''
        : change > 0
            ? '+'
            : '−';
    final delta = change == null
        ? '—'
        : '$sign${metric.format(change.abs())} ${metric.changeUnit}';
    final deltaColor = change == null || change == 0
        ? colors.textSecondaryColor
        : change > 0
            ? colors.successColor
            : colors.errorColor;
    final caption = stale
        ? 'Последняя оценка · ${DateFormat('dd.MM.yyyy').format(lastEstimateDate!.toLocal())}'
        : metric.title;
    return Padding(
        padding: const EdgeInsets.fromLTRB(3, 0, 3, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: metric == ChartMetric.intensity ? 3 : 2,
              child: Tooltip(
                message: 'О графике «${metric.infoTitle}»',
                child: InkWell(
                  onTap: () => showWorkoutChartInfo(context, metric),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              caption,
                              style: TextStyle(
                                color: colors.textPrimaryColor,
                                fontWeight: AppConstants.fontWeightSemiBold,
                                fontSize: stale
                                    ? AppConstants.fontSize13
                                    : AppConstants.fontSizeBase,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.paddingXSmall),
                          Icon(
                            Icons.info_outline,
                            size: AppConstants.iconSize20,
                            color: colors.textSecondaryColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value == null
                              ? '—'
                              : '${metric.format(value!)}${metric.unit}',
                          style: TextStyle(
                            color: colors.textPrimaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 29,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppConstants.paddingSmall),
              Expanded(
                  flex: 2,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(delta,
                            style: TextStyle(
                                color: deltaColor,
                                fontSize: AppConstants.fontSize13,
                                fontWeight: AppConstants.fontWeightSemiBold)),
                        const SizedBox(height: AppConstants.paddingXSmall),
                        Text(
                            metric == ChartMetric.strength
                                ? 'к прошлым результатам'
                                : 'к прошлой оценке',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                color: colors.activityLabelColor,
                                fontSize: AppConstants.fontSize11)),
                      ])),
            ],
          ],
        ));
  }
}
