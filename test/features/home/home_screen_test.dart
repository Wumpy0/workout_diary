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
import 'package:workout_app/features/home/presentation/widgets/charts/workout_intensity_widget.dart';
import 'package:workout_app/features/home/presentation/widgets/charts/workout_volume_widget.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ru_RU'));
  testWidgets('Ошибка, повторная загрузка и пустая история', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(ProviderScope(overrides: [
      workoutVolumeProvider.overrideWith((ref) => Stream.value(const [])),
      workoutIntensityProvider.overrideWith((ref) => Stream.value(const [])),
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
  testWidgets('Каждый график можно показать отдельно', (tester) async {
    for (final widget in const [
      WorkoutVolumeWidget(),
      WorkoutIntensityWidget()
    ]) {
      final subscriptions = <String>[];
      await tester.pumpWidget(ProviderScope(
        key: ValueKey(widget.runtimeType),
        overrides: [
          workoutVolumeProvider.overrideWith((ref) {
            subscriptions.add('volume');
            return Stream.value([(date: DateTime(2026, 12, 9), value: 750.0)]);
          }),
          workoutIntensityProvider.overrideWith((ref) {
            subscriptions.add('intensity');
            return Stream.value([(date: DateTime(2026, 12, 9), value: 72.5)]);
          }),
        ],
        child: MaterialApp(home: Scaffold(body: widget)),
      ));
      await tester.pumpAndSettle();
      final volume = widget is WorkoutVolumeWidget;
      expect(subscriptions, [volume ? 'volume' : 'intensity']);
      expect(find.text('750 кг'), volume ? findsOneWidget : findsNothing);
      expect(find.text('72,5 %'), volume ? findsNothing : findsOneWidget);
    }
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('Объём и интенсивность на главном экране, ${theme.brightness}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final today = DateTime(2026, 12, 9);
      await tester.pumpWidget(ProviderScope(overrides: [
        strengthIndexProvider.overrideWith((ref) => Stream.value(const [])),
        workoutActivityProvider.overrideWith((ref) => Stream.value(
              WorkoutActivityEntity.fromDates([today], today),
            )),
        workoutVolumeProvider.overrideWith((ref) => Stream.value([
              (date: DateTime(2026, 12, 7), value: 900.0),
              (date: DateTime(2026, 12, 8), value: 0.0),
              (date: today, value: 750.0),
            ])),
        workoutIntensityProvider.overrideWith((ref) => Stream.value([
              (date: DateTime(2026, 12, 7), value: 80.0),
              (date: DateTime(2026, 12, 8), value: null),
              (date: today, value: 72.5),
            ])),
      ], child: MaterialApp(theme: theme, home: const HomeScreen())));
      await tester.pumpAndSettle();
      Future<void> checkInfo(String title, String example) async {
        final button = find.byTooltip('О графике «$title»');
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(
          of: button,
          matching: find.byIcon(Icons.info_outline),
        ));
        await tester.pumpAndSettle();
        expect(
            find.descendant(
                of: find.byType(AlertDialog), matching: find.text(title)),
            findsOneWidget);
        expect(find.textContaining(example), findsOneWidget);
        await tester.tap(find.text('Понятно'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      }

      await checkInfo('Индекс силы', '100 пунктов');
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Объём'), findsOneWidget);
      expect(find.text('750 кг'), findsOneWidget);
      expect(find.text('+750 кг'), findsOneWidget);
      expect(find.text('Интенсивность'), findsOneWidget);
      expect(find.text('72,5 %'), findsOneWidget);
      expect(find.text('−7,5 п.п.'), findsOneWidget);
      expect(find.byTooltip('08.12.2026 · Пока нет оценки'), findsOneWidget);
      expect(find.byTooltip('09.12.2026 · Объём 750 кг'), findsOneWidget);
      await checkInfo('Объём', '600 кг');
      await checkInfo('Интенсивность', 'процентных пунктах');
    });

    testWidgets('Календарь и переход в историю, ${theme.brightness}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final today = DateTime(2026, 12, 9);
      final activity = WorkoutActivityEntity.fromDates(
          [today, DateTime(2026, 12, 1)], today);
      await tester.pumpWidget(ProviderScope(overrides: [
        workoutVolumeProvider.overrideWith((ref) => Stream.value(const [])),
        workoutIntensityProvider.overrideWith((ref) => Stream.value(const [])),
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
