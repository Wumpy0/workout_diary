import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class ExerciseSearchField extends StatelessWidget {
  const ExerciseSearchField(
      {super.key, required this.controller, this.onChanged, this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.search,
          style: TextStyle(fontSize: 15, color: colors.textPrimaryColor),
          decoration: InputDecoration(
            hintText: 'Поиск упражнений',
            hintStyle:
                TextStyle(color: colors.textSecondaryColor, fontSize: 15),
            prefixIcon:
                Icon(Icons.search, color: colors.textSecondaryColor, size: 21),
            filled: true,
            fillColor: colors.contrastBackgroundColor,
            contentPadding: const EdgeInsets.symmetric(
                vertical: AppConstants.paddingMedium),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Очистить поиск',
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        );
      },
    );
  }
}
