import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class HistoryWeekCalendar extends StatelessWidget {
  const HistoryWeekCalendar(
      {super.key,
      required this.day,
      required this.trained,
      required this.onSelect});
  final DateTime day;
  final Set<DateTime> trained;
  final ValueChanged<DateTime> onSelect;

  DateTime _shift(int offset) {
    return DateTime(day.year, day.month, day.day + offset);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final today = DateUtils.dateOnly(DateTime.now());
    Widget step(int delta) {
      return Expanded(
          child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: delta < 0 ? 'Предыдущая неделя' : 'Следующая неделя',
        onPressed: () => onSelect(_shift(delta)),
        icon: Icon(delta < 0 ? Icons.chevron_left : Icons.chevron_right,
            color: colors.accentColor),
      ));
    }

    Widget cell(DateTime date) {
      final selected = date == day;
      final active = trained.contains(date);
      final future = date.isAfter(today);
      final current = date == today;
      final radius = BorderRadius.circular(7);
      return Expanded(
          child: Semantics(
        label:
            '${DateFormat.yMMMMEEEEd("ru_RU").format(date)}${active ? ", тренировка" : ""}',
        selected: selected,
        button: true,
        excludeSemantics: true,
        onTap: () => onSelect(date),
        child: InkWell(
            onTap: () => onSelect(date),
            child: Column(children: [
              Text(
                  const [
                    'Пн',
                    'Вт',
                    'Ср',
                    'Чт',
                    'Пт',
                    'Сб',
                    'Вс'
                  ][date.weekday - 1],
                  style: TextStyle(
                      fontSize: 11, color: colors.activityLabelColor)),
              const SizedBox(height: 5),
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                    border: Border.all(
                        color: current
                            ? colors.activityTodayColor
                            : Colors.transparent),
                    borderRadius: BorderRadius.circular(9)),
                child: CustomPaint(
                    foregroundPainter: future
                        ? _FutureBorder(colors.activityFutureColor)
                        : null,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: radius,
                          color: active
                              ? colors.activityActiveColor
                              : future
                                  ? null
                                  : colors.activityInactiveColor),
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${date.day}',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: active
                                      ? colors.onAccentColor
                                      : future
                                          ? colors.activityLabelColor
                                          : colors.textPrimaryColor))),
                    )),
              ),
              const SizedBox(height: 5),
              Container(
                  width: 16,
                  height: 3,
                  decoration: BoxDecoration(
                      color: selected ? colors.accentColor : null,
                      borderRadius: BorderRadius.circular(2))),
            ])),
      ));
    }

    return Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingSmall,
            vertical: AppConstants.paddingMedium),
        child: Row(children: [
          step(-7),
          for (var i = 1; i <= 7; i++) cell(_shift(i - day.weekday)),
          step(7)
        ]));
  }
}

class _FutureBorder extends CustomPainter {
  const _FutureBorder(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5), const Radius.circular(7)));
    for (final metric in path.computeMetrics()) {
      for (double i = 0; i < metric.length; i += 6) {
        canvas.drawPath(
            metric.extractPath(i, math.min(i + 3, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FutureBorder oldDelegate) {
    return oldDelegate.color != color;
  }
}
