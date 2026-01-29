import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История тренировок'),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingXLarge),
                decoration: BoxDecoration(
                  color: AppColors.primaryIndigo
                      .withOpacity(AppConstants.opacityMedium),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history,
                  size: AppConstants.iconSizeXXXLarge,
                  color: AppColors.primaryIndigo,
                ),
              ),
              const SizedBox(height: AppConstants.paddingXXLarge),
              Text(
                'История тренировок',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
              Text(
                'Ваша история тренировок будет отображаться здесь',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF94A3B8),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
