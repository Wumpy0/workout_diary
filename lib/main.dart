import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/navigation/pages/splash_screen.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/presentation/providers/settings_repository_providers.dart';
import 'features/settings/presentation/providers/app_settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация локали для DateFormat
  await initializeDateFormatting('ru_RU');
  
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        // Переопределяем settingsRepositoryProvider с инициализированным SharedPreferences
        settingsRepositoryProvider.overrideWithValue(
          SettingsRepositoryImpl(prefs),
        ),
      ],
      child: const _MaterialAppWrapper(),
    ),
  );
}

/// Обёртка для слушания изменений темы
///
/// Отделена от главного приложения для минимизации перестроений.
/// Только эта обёртка пересчитывается при смене темы.
class _MaterialAppWrapper extends ConsumerWidget {
  const _MaterialAppWrapper();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Слушаем только значение ThemeMode (не весь appSettingsProvider)
    // для оптимизации перформанса
    final themeMode = ref.watch(
      themeModeProvider.select((mode) => mode),
    );

    return MaterialApp(
      title: 'Workout Diary',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const MyApp(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Главное приложение
///
/// StatelessWidget - не слушает изменения темы напрямую.
/// Дочерние виджеты получают тему через Theme.of(context).
/// Это минимизирует пересчёты при смене темы.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}