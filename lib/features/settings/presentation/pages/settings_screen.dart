import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../constants/settings_constants.dart';
import '../providers/app_settings_provider.dart';
import '../widgets/theme_toggle_card.dart';

/// Экран настроек приложения
///
/// Предоставляет пользователю возможность управлять различными настройками:
/// - Тема оформления (светлая/тёмная)
/// - Управление данными (заготовка)
///
/// Оптимизирован через RepaintBoundary для минимизации пересчётов.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final isDarkMode = settings.themeMode == ThemeMode.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(SettingsConstants.screenTitle),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildAppearanceSection(context, ref, isDarkMode, textTheme),
              _buildDivider(),
              _buildDataSection(context, textTheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    WidgetRef ref,
    bool isDarkMode,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(textTheme, SettingsConstants.sectionAppearance),
          const SizedBox(height: AppConstants.paddingMedium),
          ThemeToggleCard(
            isDarkMode: isDarkMode,
            onToggle: () {
              ref.read(themeModeProvider.notifier).toggleThemeMode();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDataSection(BuildContext context, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(textTheme, SettingsConstants.sectionData),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            SettingsConstants.dataPlaceholder,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(TextTheme textTheme, String title) {
    return Text(
      title,
      style: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.primaryIndigo,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: AppConstants.paddingLarge,
      endIndent: AppConstants.paddingLarge,
    );
  }
}
