import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/workout_activity_entity.dart';

class ActivityCalendar extends StatelessWidget {
  final WorkoutActivityEntity activity;
  const ActivityCalendar({super.key, required this.activity});

  static const _months = [
    'Янв',
    'Фев',
    'Мар',
    'Апр',
    'Май',
    'Июн',
    'Июл',
    'Авг',
    'Сен',
    'Окт',
    'Ноя',
    'Дек'
  ];
  static const _weekdays = ['Пн', '', 'Ср', '', 'Пт', '', 'Вс'];
  static const _weeks = WorkoutActivityEntity.weekCount;
  static const _gap = AppConstants.paddingXSmall;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final start = activity.startDate;
    final style = TextStyle(
        fontSize: AppConstants.fontSize11, color: colors.activityLabelColor);
    DateTime dateAt(int index) =>
        DateTime(start.year, start.month, start.day + index);
    return LayoutBuilder(builder: (context, constraints) {
      final labelWidth =
          math.min(40.0, MediaQuery.textScalerOf(context).scale(24));
      final width = constraints.maxWidth - labelWidth - _gap;
      final size = (width - (_weeks - 1) * _gap) / _weeks;
      final pitch = size + _gap;
      // При смене месяца в первой неделе подписи не должны накладываться.
      final labels = <Widget>[];
      final monthWidth =
          math.min(width / 4, MediaQuery.textScalerOf(context).scale(26));
      var nextLeft = 0.0;
      for (var index = 0; index < _weeks * 7; index++) {
        final date = dateAt(index);
        if (index != 0 && date.day != 1) continue;
        final left = math.max(
            nextLeft, math.min(width - monthWidth, (index ~/ 7) * pitch));
        labels.add(Positioned(
            left: left,
            width: monthWidth,
            top: 0,
            bottom: 0,
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(_months[date.month - 1], style: style))));
        nextLeft = left + monthWidth;
      }
      return Column(children: [
        Padding(
            padding: EdgeInsets.only(left: labelWidth + _gap),
            child: SizedBox(
                height: math.max(15.0, size), child: Stack(children: labels))),
        for (var day = 0; day < 7; day++)
          Padding(
              padding: const EdgeInsets.only(top: _gap),
              child: Row(children: [
                SizedBox(
                    width: labelWidth,
                    height: size,
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(_weekdays[day], style: style))),
                for (var week = 0; week < _weeks; week++)
                  Padding(
                      padding: const EdgeInsets.only(left: _gap),
                      child: SizedBox.square(
                          dimension: size,
                          child: _buildDay(colors, dateAt(week * 7 + day)))),
              ])),
      ]);
    });
  }

  Widget _buildDay(AppColorsTheme colors, DateTime date) {
    final today = date == activity.today;
    final future = date.isAfter(activity.today);
    final active = activity.trainingDays.contains(date);
    final status = future
        ? 'будущий день'
        : active
            ? 'тренировка'
            : 'без тренировки';
    final label =
        '${date.day}.${date.month}.${date.year}${today ? ', сегодня' : ''} · $status';
    return Tooltip(
        message: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(today ? 5 : 3),
            border: today ? Border.all(color: colors.activityTodayColor) : null,
          ),
          child: Padding(
              padding: EdgeInsets.all(today ? 2 : 0),
              child: future
                  ? CustomPaint(
                      painter: _FutureDayPainter(colors.activityFutureColor))
                  : DecoratedBox(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: active
                              ? colors.activityActiveColor
                              : colors.activityInactiveColor))),
        ));
  }
}

class _FutureDayPainter extends CustomPainter {
  final Color color;
  const _FutureDayPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5), const Radius.circular(3)));
    for (final metric in path.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 5) {
        canvas.drawPath(metric.extractPath(offset, offset + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FutureDayPainter oldDelegate) =>
      oldDelegate.color != color;
}
