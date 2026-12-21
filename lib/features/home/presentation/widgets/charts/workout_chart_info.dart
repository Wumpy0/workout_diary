import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import 'workout_chart.dart';

extension WorkoutChartInfo on ChartMetric {
  String get infoTitle => this == ChartMetric.strength ? 'Индекс силы' : title;

  String get _description {
    return switch (this) {
      ChartMetric.strength => 'Индекс показывает, как меняется ваша сила. '
          '100 пунктов — базовый уровень, 105 — рост на 5 %.\n\n'
          'Для каждого упражнения оцениваем максимум на одно повторение по лучшему подходу с весом на 1–10 повторений. '
          'База — среднее за первые три тренировки с оценкой. '
          'С четвёртой тренировки упражнение участвует в общем индексе.\n\n'
          'Справа показано среднее изменение в пунктах с прошлого выполнения тех же упражнений. '
          'Поэтому оно может отличаться от разницы между соседними точками.',
      ChartMetric.volume =>
        'Объём показывает, сколько килограммов вы подняли за тренировку. '
            'Для каждого подхода умножаем вес на число повторений и складываем результаты.\n\n'
            'Например, 3 подхода по 10 повторений с весом 20 кг дают 600 кг. '
            'Собственный вес автоматически не прибавляется.\n\n'
            'Справа показана разница в килограммах с предыдущей тренировкой.',
      ChartMetric.intensity =>
        'Интенсивность — это вес в подходе в процентах от максимума на одно повторение.\n\n'
            'Для каждого упражнения берём лучший расчётный максимум за последние пять тренировок с этим упражнением до текущей. '
            'При максимуме 100 кг подход с весом 75 кг даёт 75 %. '
            'Сначала усредняем оценки подходов в каждом упражнении, затем оценки упражнений.\n\n'
            'Справа показано изменение с прошлой оценки в процентных пунктах. '
            'Рост с 70 % до 75 % даёт +5 п. п.',
    };
  }
}

Future<void> showWorkoutChartInfo(BuildContext context, ChartMetric metric) {
  final colors = context.themeColors;
  final gap = metric == ChartMetric.volume
      ? ''
      : 'Пустой кружок означает, что данных для оценки пока нет. ';
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: colors.surfaceColor,
      title: Text(metric.infoTitle),
      content: Text(
        '${metric._description}\n\n'
        'На графике до восьми последних завершённых тренировок. '
        '$gapУдерживайте точку, чтобы увидеть дату и результат.',
        style: TextStyle(color: colors.textPrimaryColor),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Понятно'),
        ),
      ],
    ),
  );
}
