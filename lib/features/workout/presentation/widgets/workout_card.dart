import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Карточка с информацией о тренировке
///
/// Отображает название, продолжительность и сожженные калории тренировки.
/// Может быть нажата для выполнения пользовательского действия.
class WorkoutCard extends StatelessWidget {
  /// Название тренировки
  final String title;
  
  /// Продолжительность тренировки
  final String duration;
  
  /// Количество сожженных калорий
  final String calories;
  
  /// Иконка для визуализации типа тренировки
  final IconData icon;
  
  /// Callback при нажатии на карточку
  final VoidCallback? onTap;

  const WorkoutCard({
    super.key,
    required this.title,
    required this.duration,
    required this.calories,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: context.themeColors.accentColor.withOpacity(AppConstants.opacityLight),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Icon(
                  icon,
                  color: context.themeColors.accentColor,
                  size: AppConstants.iconSizeLarge,
                ),
              ),
              const SizedBox(width: AppConstants.paddingLarge),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppConstants.paddingSmall),
                    Row(
                      children: [
                        Text(
                          'Время: $duration',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(width: AppConstants.paddingLarge),
                        Text(
                          'Калории: $calories',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: AppConstants.iconSizeSmall),
            ],
          ),
        ),
      ),
    );
  }
}
