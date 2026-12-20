import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/strength_point_entity.dart';

class StrengthChart extends StatelessWidget {
  final List<StrengthPointEntity> points;
  const StrengthChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final date = DateFormat('dd.MM.yyyy');
    final height = points.any((point) => !point.hasScore) ? 137.0 : 117.0;
    return AspectRatio(
      aspectRatio: 300 / height,
      child: LayoutBuilder(builder: (context, constraints) {
        final scale = constraints.maxWidth / 300;
        final halfGap = points.length > 1 ? 131 / (points.length - 1) : 150.0;
        return Stack(fit: StackFit.expand, children: [
          CustomPaint(
              painter: _StrengthChartPainter(
                  points, colors, DefaultTextStyle.of(context).style)),
          for (final (i, point) in points.indexed)
            Positioned(
              left: i == 0 ? 0 : scale * (_x(i, points.length) - halfGap),
              right: i == points.length - 1
                  ? 0
                  : scale * (300 - _x(i, points.length) - halfGap),
              top: 0,
              bottom: 0,
              child: Tooltip(
                message:
                    '${date.format(point.date.toLocal())} · ${point.hasScore ? 'Индекс ${point.index!.round()}' : 'Пока нет оценки'}',
                child: const Listener(behavior: HitTestBehavior.opaque),
              ),
            ),
        ]);
      }),
    );
  }
}

double _x(int i, int count) => count == 1 ? 139 : 8 + i * 262 / (count - 1);

class _StrengthChartPainter extends CustomPainter {
  final List<StrengthPointEntity> points;
  final AppColorsTheme colors;
  final TextStyle textStyle;
  _StrengthChartPainter(this.points, this.colors, this.textStyle);

  // Три деления и запас по краям. Минимальный шаг ограничивает масштаб
  // при небольших колебаниях или одинаковых значениях.
  ({double middle, double step}) _scale(List<double> values) {
    if (values.isEmpty) return (middle: 100.0, step: 5.0);
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final target = math.max(5.0, (high - low) / 2);
    final magnitude =
        math.pow(10, (math.log(target) / math.ln10).floor()).toDouble();
    for (final factor in const [
      1.0,
      1.5,
      2.0,
      2.5,
      3.0,
      4.0,
      5.0,
      7.5,
      10.0,
      15.0
    ]) {
      final step = math.max(5.0, (magnitude * factor).roundToDouble());
      if (step < target) continue;
      final center = low + (high - low) / 2;
      final middle = (center / step).roundToDouble() * step;
      if (low >= middle - step * 1.1 && high <= middle + step * 1.4) {
        return (middle: middle, step: step);
      }
    }
    return (middle: low + target, step: target);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final ratio = size.width / 300;
    canvas.scale(ratio);
    final values =
        points.map((point) => point.index).whereType<double>().toList();
    final scale = _scale(values);
    final grid = Paint()..color = colors.strengthGridColor;
    for (var i = -1; i <= 1; i++) {
      final y = 67.0 + i * 39;
      for (double x = 8; x < 270; x += 7) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), grid);
      }
      if (values.isNotEmpty) {
        final value = scale.middle - i * scale.step;
        _text(canvas, value.round().toString(), colors.activityLabelColor, 11,
            Offset(298, y),
            maxWidth: 23);
      }
    }
    _text(canvas, 'СИЛА', colors.strengthWatermarkColor, 76,
        const Offset(139, 68),
        maxWidth: 248, center: true);

    final positions = <Offset>[];
    final segment = <Offset>[];
    for (final (i, point) in points.indexed) {
      final value = point.index;
      final x = _x(i, points.length);
      if (value == null) {
        _drawSegment(canvas, segment);
        segment.clear();
        canvas.drawCircle(
            Offset(x, 128),
            3.5,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = colors.activityLabelColor);
        continue;
      }
      final position = Offset(x, 67 - (value - scale.middle) / scale.step * 39);
      segment.add(position);
      positions.add(position);
    }
    _drawSegment(canvas, segment);
    for (final position in positions) {
      final radius = position == positions.last ? 5.0 : 3.2;
      canvas.drawCircle(
          position, radius, Paint()..color = colors.strengthPointColor);
      canvas.drawCircle(
          position,
          radius,
          Paint()
            ..color = colors.backgroundColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
    canvas.restore();
  }

  void _drawSegment(Canvas canvas, List<Offset> segment) {
    if (segment.length < 2) return;
    final line = Path()..addPolygon(segment, false);
    final area = Path.from(line)
      ..lineTo(segment.last.dx, 116)
      ..lineTo(segment.first.dx, 116)
      ..close();
    canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.strengthFillColor,
              colors.strengthFillColor.withAlpha(0)
            ],
          ).createShader(area.getBounds()));
    canvas.drawPath(
        line,
        Paint()
          ..color = colors.strengthLineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round);
  }

  void _text(
      Canvas canvas, String text, Color color, double fontSize, Offset anchor,
      {required double maxWidth, bool center = false}) {
    final painter = TextPainter(
        text: TextSpan(
            text: text,
            style: textStyle.copyWith(
                height: 1,
                fontSize: fontSize,
                color: color,
                fontWeight: center ? FontWeight.w900 : FontWeight.normal)),
        textDirection: TextDirection.ltr)
      ..layout();
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(math.min(1, maxWidth / painter.width));
    painter.paint(canvas,
        Offset(-painter.width * (center ? 0.5 : 1), -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(_StrengthChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.colors != colors ||
      oldDelegate.textStyle != textStyle;
}
