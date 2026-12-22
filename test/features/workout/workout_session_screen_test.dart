import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/sets/domain/entities/set_entity.dart';
import 'package:workout_app/features/workout/presentation/pages/workout_session_screen.dart';
import 'package:workout_app/features/workout/presentation/widgets/workout_set_row.dart';

void main() {
  testWidgets(
      'Значок только у заполненной заметки, просмотр не вызывает редактирование',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 550));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var edited = false;
    final note = List.filled(30, 'Пауза в нижней точке').join('\n');
    final notes = ['', '  \n ', note];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(children: [
            for (final (index, text) in notes.indexed)
              WorkoutSetRow(
                set: SetEntity(
                    weight: 125.5, reps: 10, notes: text, restTime: index * 45),
                number: index + 1,
                onEdit: () => edited = true,
                onDelete: () => fail('Удаление не ожидалось'),
              ),
          ]),
        ),
      ),
    ));
    final icon = find.byIcon(Icons.sticky_note_2_outlined);
    expect(icon, findsOneWidget);
    for (final seconds in [0, 45, 90]) {
      expect(find.textContaining('Отдых: $seconds сек', findRichText: true),
          findsOneWidget);
    }
    expect(find.byTooltip('Заметка к подходу 3'), findsOneWidget);
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(find.text(note), findsOneWidget);
    expect(find.text('Заметка к подходу 3'), findsOneWidget);
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();
    expect(edited, isFalse);
    await tester.tap(find.byTooltip('Редактировать подход 3'));
    expect(edited, isTrue);
  });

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
