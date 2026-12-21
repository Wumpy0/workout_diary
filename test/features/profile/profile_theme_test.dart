import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:workout_app/core/providers/theme_provider.dart';
import 'package:workout_app/features/home/presentation/providers/home_providers.dart';
import 'package:workout_app/features/profile/domain/entities/user_entity.dart';
import 'package:workout_app/features/profile/presentation/pages/profile_screen.dart';
import 'package:workout_app/features/profile/presentation/providers/profile_presentation_providers.dart';
import 'package:workout_app/main.dart';

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, bool>{};
  final bool unavailable;

  _Preferences({this.unavailable = false});

  @override
  Future<bool?> getBool(String key) async {
    if (unavailable) throw StateError('Ошибка чтения');
    return values[key];
  }

  @override
  Future<void> setBool(String key, bool value) async {
    if (unavailable) throw StateError('Ошибка записи');
    values[key] = value;
  }
}

void main() {
  Future<void> openProfile(WidgetTester tester, _Preferences preferences,
      {UserEntity? user}) async {
    final mode = await ThemeController.load(preferences: preferences);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        themeModeProvider.overrideWith(() => ThemeController(
              initialMode: mode,
              preferences: preferences,
            )),
        currentUserProvider.overrideWith((ref) async => user),
        hasOngoingWorkoutProvider
            .overrideWith((ref) async => throw StateError('Тест')),
      ],
      child: const MyApp(),
    ));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
        );
    await tester.pumpAndSettle();
  }

  testWidgets('Профиль переключает тему приложения и восстанавливает выбор',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final preferences = _Preferences();
    final user = UserEntity(name: 'Анна', createdAt: DateTime(2026));
    await openProfile(tester, preferences, user: user);
    final app = find.byType(MaterialApp);
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.dark);
    await tester.tap(find.byTooltip('Включить светлую тему'));
    await tester.pumpAndSettle();
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.light);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    expect(find.text('Анна'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await openProfile(tester, preferences, user: user);
    expect(tester.widget<MaterialApp>(app).themeMode, ThemeMode.light);
    await tester.tap(find.byTooltip('Включить тёмную тему'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    expect(
        await ThemeController.load(preferences: preferences), ThemeMode.dark);
  });

  testWidgets('До создания профиля тема меняется даже при ошибке хранилища',
      (tester) async {
    await openProfile(tester, _Preferences(unavailable: true));
    expect(find.text('Создание профиля'), findsOneWidget);
    await tester.tap(find.byTooltip('Включить светлую тему'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    expect(find.textContaining('Не удалось сохранить тему'), findsOneWidget);
  });
}
