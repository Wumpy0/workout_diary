import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Карточка со статистикой (количество, значение, иконка)
/// 
/// Отображает метрику с большим числом, иконкой и описанием.
/// Используется для показа статистики приложения.
class StatsCard extends StatelessWidget {
  /// Метка (описание статистики)
  final String label;
  
  /// Значение (основное число)
  final String value;
  
  /// Иконка для визуализации
  final IconData icon;
  
  /// Цвет карточки (опционально)
  final Color? color;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? AppColors.primaryIndigo;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.padding10, horizontal: AppConstants.paddingSmall),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(AppConstants.paddingSmall),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(AppConstants.opacityLight),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: cardColor,
                  size: AppConstants.iconSize26,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.padding6),
            Flexible(
              child: Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppConstants.fontSizeLarge,
                  fontWeight: AppConstants.fontWeightBold,
                  color: cardColor,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.padding2),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  overflow: TextOverflow.ellipsis,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
