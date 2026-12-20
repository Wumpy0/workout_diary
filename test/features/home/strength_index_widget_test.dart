import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/home/domain/entities/strength_point_entity.dart';
import 'package:workout_app/features/home/presentation/providers/home_providers.dart';
import 'package:workout_app/features/home/presentation/widgets/strength/strength_chart.dart';
import 'package:workout_app/features/home/presentation/widgets/strength/strength_index_widget.dart';

void main() {
  Future<void> show(WidgetTester tester, List<double?> scores,
      {double change = 0, bool light = false}) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final points = [
      for (final (i, value) in scores.indexed)
        StrengthPointEntity(
            workoutId: i + 1,
            date: DateTime(2026, 1, i + 1),
            index: value,
            change: value == null ? null : change,
            exerciseCount: value == null ? 0 : 1)
    ];
    await tester.pumpWidget(ProviderScope(
        overrides: [
          strengthIndexProvider.overrideWith((ref) => Stream.value(points)),
        ],
        child: MaterialApp(
            theme: light ? AppTheme.light : AppTheme.dark,
            home: const Scaffold(body: StrengthIndexWidget()))));
    await tester.pumpAndSettle();
  }

  testWidgets('Пустая история', (t) async {
    await show(t, []);
    expect(find.textContaining('Завершите первую'), findsOneWidget);
  });
  testWidgets('Формирование базы', (t) async {
    await show(t, [null, null, null]);
    expect(find.textContaining('Пока нет оценки'), findsOneWidget);
  });
  testWidgets('Первый индекс и отрицательное изменение', (t) async {
    await show(t, [null, null, null, 105.4], change: -2.2, light: true);
    expect(find.text('105'), findsOneWidget);
    expect(find.text('−2 п.'), findsOneWidget);
  });
  testWidgets('Одинаковые значения, разрыв, последние восемь тренировок',
      (t) async {
    await show(t, [98, 103, 103, null, 103, 103, 103, 103, 103]);
    expect(
        t.widget<StrengthChart>(find.byType(StrengthChart)).points.length, 8);
    expect(find.text('0 п.'), findsOneWidget);
    expect(find.byTooltip('01.01.2026 · Индекс 98'), findsNothing);
    final marker = find.byTooltip('04.01.2026 · Пока нет оценки');
    await t.longPress(marker);
    await t.pumpAndSettle();
    expect(find.text('04.01.2026 · Пока нет оценки'), findsOneWidget);
  });
  testWidgets('Датированная последняя оценка', (t) async {
    await show(t, [102, null], change: 3);
    expect(find.text('Последняя оценка · 01.01.2026'), findsOneWidget);
    expect(find.text('+3 п.'), findsOneWidget);
  });
}
