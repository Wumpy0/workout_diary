import 'package:flutter/material.dart';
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: bgColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: bgColor,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: bgColor,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
