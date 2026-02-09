import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../constants/settings_constants.dart';

/// Карточка для переключения темы приложения
///
/// Отображает текущий режим темы с возможностью переключения через switch.
/// Оптимизирован с const конструктором и Switch.adaptive.
class ThemeToggleCard extends StatelessWidget {
  const ThemeToggleCard({
    required this.isDarkMode,
    required this.onToggle,
    super.key,
  });

  final bool isDarkMode;
  final VoidCallback onToggle;

  IconData get _themeIcon =>
      isDarkMode ? Icons.dark_mode : Icons.light_mode;

  String get _themeDescription =>
      isDarkMode ? SettingsConstants.themeDark : SettingsConstants.themeLight;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildThemeInfo(context),
              _buildThemeSwitch(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeInfo(BuildContext context) {
    return Row(
      children: [
        _buildThemeIcon(),
        const SizedBox(width: AppConstants.paddingMedium),
        _buildThemeText(context),
      ],
    );
  }

  Widget _buildThemeIcon() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.primaryIndigo.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Icon(
        _themeIcon,
        color: AppColors.primaryIndigo,
        size: AppConstants.iconSizeMedium,
      ),
    );
  }

  Widget _buildThemeText(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          SettingsConstants.themeLabel,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
        ),
        const SizedBox(height: AppConstants.padding6),
        Text(
          _themeDescription,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.darkTextSecondary,
              ),
        ),
      ],
    );
  }

  Widget _buildThemeSwitch() {
    return Switch.adaptive(
      value: isDarkMode,
      onChanged: (_) => onToggle(),
      activeColor: AppColors.primaryIndigo,
    );
  }
}
