import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/workout/presentation/pages/workout_session_screen.dart';

void main() {
  testWidgets(
      'Отдельный экран тренировки вызывает переданные действия и поддерживает возврат',
      (tester) async {
    var confirmed = false;
    var added = false;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: Builder(builder: (context) {
        return Scaffold(
            body: TextButton(
          onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => WorkoutSessionScreen(
                  title: '9 декабря 2026',
                  actionTooltip: 'Сохранить изменения',
                  items: const [],
                  onConfirm: () => confirmed = true,
                  onAddExercise: () => added = true,
                  onOpenForm: (_, item, set) {},
                  onDelete: (_, set) {},
                ),
              )),
          child: const Text('Открыть'),
        ));
      }),
    ));
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('9 декабря 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Добавить упражнение'));
    expect(added, isTrue);
    expect(confirmed, isFalse);
    await tester.tap(find.byTooltip('Сохранить изменения'));
    expect(confirmed, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Открыть'), findsOneWidget);
  });
}
