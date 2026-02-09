import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Кнопка быстрого действия
///
/// Компактная кнопка для выполнения быстрого действия с иконкой и текстом.
/// Используется в сетке 2x2 для быстрого доступа к функциям.
class QuickActionButton extends StatelessWidget {
  /// Метка кнопки
  final String label;
  
  /// Иконка для кнопки
  final IconData icon;
  
  /// Callback при нажатии
  final VoidCallback onPressed;
  
  /// Цвет фона (опционально)
  final Color? backgroundColor;

  const QuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primaryIndigo;
    
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingXLarge, horizontal: AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(AppConstants.opacityLight),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
            color: bgColor.withOpacity(AppConstants.opacityMediumHigh),
            width: AppConstants.borderWidth,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppConstants.iconSizeLarge,
              color: bgColor,
            ),
            const SizedBox(height: AppConstants.paddingSmall),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: bgColor,
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
