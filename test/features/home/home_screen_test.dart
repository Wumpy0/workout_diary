import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/history/presentation/pages/workout_history_screen.dart';
import 'package:workout_app/features/history/presentation/providers/history_providers.dart';
import 'package:workout_app/features/home/domain/entities/workout_activity_entity.dart';
import 'package:workout_app/features/home/presentation/pages/home_screen.dart';
import 'package:workout_app/features/home/presentation/providers/home_providers.dart';
import 'package:workout_app/features/home/presentation/widgets/activity/workout_streak_badge.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ru_RU'));
  testWidgets('Ошибка, повторная загрузка и пустая история', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(ProviderScope(overrides: [
      strengthIndexProvider.overrideWith((ref) => Stream.value(const [])),
      workoutActivityProvider.overrideWith((ref) {
        attempts++;
        if (attempts == 1) return Stream.error(StateError('Ошибка'));
        return Stream.value(
            WorkoutActivityEntity.fromDates([], DateTime(2026, 1, 1)));
      }),
    ], child: const MaterialApp(home: HomeScreen())));
    await tester.pumpAndSettle();
    expect(find.text('История тренировок'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    expect(
        find.byTooltip('1.1.2026, сегодня · без тренировки'), findsOneWidget);
  });

  testWidgets('Изображение серии меняется на границах уровней', (tester) async {
    const levels = {
      1: '01-lavender',
      2: '02-lilac',
      4: '04-peach',
      8: '08-amber',
      12: '12-scarlet',
      24: '24-ruby',
      104: '24-ruby'
    };
    for (final entry in levels.entries) {
      await tester.pumpWidget(MaterialApp(
          home: Center(child: WorkoutStreakBadge(weeks: entry.key))));
      await tester.pumpAndSettle();
      final image = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect((image.bytesLoader as SvgAssetLoader).assetName,
          'assets/streak-flames/${entry.value}.svg');
    }
  });
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('Календарь и переход в историю, ${theme.brightness}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final today = DateTime(2026, 12, 9);
      final activity = WorkoutActivityEntity.fromDates(
          [today, DateTime(2026, 12, 1)], today);
      await tester.pumpWidget(ProviderScope(overrides: [
        strengthIndexProvider.overrideWith((ref) => Stream.value(const [])),
        workoutActivityProvider.overrideWith((ref) => Stream.value(activity)),
        workoutDaysProvider
            .overrideWith((ref, day) => Stream.value(<DateTime>{})),
        dayWorkoutsProvider.overrideWith((ref, day) => Stream.value(const [])),
      ], child: MaterialApp(theme: theme, home: const HomeScreen())));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(find.byTooltip('9.12.2026, сегодня · тренировка'), findsOneWidget);
      expect(find.byTooltip('13.12.2026 · будущий день'), findsOneWidget);
      expect(find.text('Сен'), findsOneWidget);
      await tester.tap(find.text('История тренировок'));
      await tester.pumpAndSettle();
      expect(find.byType(WorkoutHistoryScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Активность'), findsOneWidget);
    });
  }
}
