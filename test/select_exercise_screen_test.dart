import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/exercises/domain/entities/exercise_entity.dart';
import 'package:workout_app/features/exercises/presentation/pages/select_exercise_screen.dart';
import 'package:workout_app/features/exercises/presentation/providers/exercise_presentation_providers.dart';

void main() {
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('Поиск и очистка на узком экране, ${theme.brightness}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 550));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final items = [
        ExerciseEntity(
            exerciseId: 1,
            name: 'Жим гантелей',
            muscleGroup: 'Грудь',
            type: 'Базовое',
            createdAt: DateTime(2026))
      ];
      await tester.pumpWidget(ProviderScope(
          overrides: [
            exercisesStreamProvider.overrideWith((ref) => Stream.value(items)),
            exerciseSearchProvider.overrideWith((ref, criteria) => Stream.value(
                items
                    .where((item) => item.name.contains(criteria.query))
                    .toList())),
          ],
          child: MaterialApp(
              theme: theme,
              home: SelectExerciseScreen(onSelect: (_) async => false))));
      await tester.pumpAndSettle();
      expect(find.text('Жим гантелей'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Тяга');
      await tester.pumpAndSettle();
      expect(find.text('Упражнения не найдены'), findsOneWidget);
      await tester.tap(find.byTooltip('Очистить поиск'));
      await tester.pumpAndSettle();
      expect(find.text('Жим гантелей'), findsOneWidget);
    });
  }
}
